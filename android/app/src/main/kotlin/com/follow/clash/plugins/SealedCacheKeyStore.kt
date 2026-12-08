package com.follow.clash.plugins

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.io.File
import java.security.KeyStore
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Wraps the protected-profile cache key with a non-exportable Keystore AES key
 * and keeps only the wrapped bytes on disk. Both the Flutter channel and the
 * native service's own quick setup read it from here.
 */
object SealedCacheKeyStore {
    private const val ANDROID_KEYSTORE = "AndroidKeyStore"
    private const val FILE_NAME = "sealed_profile_cache_key.bin"
    private const val CIPHER = "AES/GCM/NoPadding"
    private const val KEY_SIZE = 32
    private const val FILE_VERSION: Byte = 1
    private const val NONCE_SIZE = 12
    private const val TAG_BITS = 128

    @Synchronized
    fun obtain(context: Context, alias: String): ByteArray {
        val keyStore = loadKeyStore()
        val file = fileOf(context)
        if (keyStore.containsAlias(alias) && file.exists()) {
            try {
                return unwrap(keyStore, alias, file.readBytes())
            } catch (_: Exception) {
                runCatching { keyStore.deleteEntry(alias) }
            }
        }
        val wrapper = if (keyStore.containsAlias(alias)) {
            keyStore.getKey(alias, null) as SecretKey
        } else {
            generateWrapper(alias)
        }
        val cacheKey = ByteArray(KEY_SIZE)
        SecureRandom().nextBytes(cacheKey)
        file.parentFile?.mkdirs()
        file.writeBytes(wrap(wrapper, cacheKey))
        return cacheKey
    }

    private fun generateWrapper(alias: String): SecretKey {
        val generator = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES,
            ANDROID_KEYSTORE,
        )
        generator.init(
            KeyGenParameterSpec.Builder(
                alias,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setKeySize(KEY_SIZE * 8)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .build(),
        )
        return generator.generateKey()
    }

    private fun wrap(wrapper: SecretKey, cacheKey: ByteArray): ByteArray {
        val cipher = Cipher.getInstance(CIPHER)
        cipher.init(Cipher.ENCRYPT_MODE, wrapper)
        val nonce = cipher.iv
        val ciphertext = cipher.doFinal(cacheKey)
        return byteArrayOf(FILE_VERSION) + nonce + ciphertext
    }

    private fun unwrap(
        keyStore: KeyStore,
        alias: String,
        data: ByteArray,
    ): ByteArray {
        if (data.size <= 1 + NONCE_SIZE || data[0] != FILE_VERSION) {
            throw IllegalStateException("invalid sealed cache key file")
        }
        val nonce = data.copyOfRange(1, 1 + NONCE_SIZE)
        val ciphertext = data.copyOfRange(1 + NONCE_SIZE, data.size)
        val wrapper = keyStore.getKey(alias, null) as SecretKey
        val cipher = Cipher.getInstance(CIPHER)
        cipher.init(Cipher.DECRYPT_MODE, wrapper, GCMParameterSpec(TAG_BITS, nonce))
        val cacheKey = cipher.doFinal(ciphertext)
        if (cacheKey.size != KEY_SIZE) {
            throw IllegalStateException("invalid sealed cache key length")
        }
        return cacheKey
    }

    private fun fileOf(context: Context): File = File(context.filesDir, FILE_NAME)

    private fun loadKeyStore(): KeyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply {
        load(null)
    }
}
