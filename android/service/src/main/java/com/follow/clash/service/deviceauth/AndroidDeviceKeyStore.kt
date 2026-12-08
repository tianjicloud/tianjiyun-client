package com.follow.clash.service.deviceauth

import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.security.keystore.StrongBoxUnavailableException
import com.follow.clash.core.mobile.DeviceSignerCallback
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.Signature
import java.security.spec.ECGenParameterSpec

data class DeviceKeyAttestationResult(
    val alias: String,
    val publicKeySpkiDer: ByteArray,
    val attestationChainDer: List<ByteArray>,
    val strongBoxBacked: Boolean,
)

class AndroidDeviceKeyStore(
    private val providerName: String = ANDROID_KEYSTORE_PROVIDER,
) {
    fun generateAttestedKey(
        alias: String,
        attestationChallenge: ByteArray,
        preferStrongBox: Boolean = true,
    ): DeviceKeyAttestationResult {
        require(alias.isNotBlank()) { "key alias must not be blank" }
        require(attestationChallenge.isNotEmpty()) { "attestation challenge must not be empty" }

        val keyStore = loadKeyStore()
        if (keyStore.containsAlias(alias)) {
            keyStore.deleteEntry(alias)
        }

        val strongBoxUsed = generateKeyPairInternal(alias, attestationChallenge, preferStrongBox)
        val chain = getAttestationCertificateChain(alias)
        val spki = getPublicKeySpki(alias)
        return DeviceKeyAttestationResult(
            alias = alias,
            publicKeySpkiDer = spki,
            attestationChainDer = chain,
            strongBoxBacked = strongBoxUsed,
        )
    }

    fun getAttestationCertificateChain(alias: String): List<ByteArray> {
        val keyStore = loadKeyStore()
        val chain = keyStore.getCertificateChain(alias)
            ?: throw IllegalStateException("no certificate chain for alias $alias")
        return chain.map { it.encoded }
    }

    fun getPublicKeySpki(alias: String): ByteArray {
        val keyStore = loadKeyStore()
        val cert = keyStore.getCertificate(alias)
            ?: throw IllegalStateException("no certificate for alias $alias")
        return cert.publicKey.encoded
    }

    fun signMessageSha256(alias: String, message: ByteArray): ByteArray {
        val entry = loadPrivateKeyEntry(alias)
        val signature = Signature.getInstance("SHA256withECDSA")
        signature.initSign(entry.privateKey)
        signature.update(message)
        return signature.sign()
    }

    fun signDigestNone(alias: String, digest: ByteArray): ByteArray {
        require(digest.size == 32) { "expected 32-byte SHA-256 digest, got ${digest.size}" }
        val entry = loadPrivateKeyEntry(alias)
        val signature = Signature.getInstance("NONEwithECDSA")
        signature.initSign(entry.privateKey)
        signature.update(digest)
        return signature.sign()
    }

    fun asMobileCallback(alias: String): DeviceSignerCallback = object : DeviceSignerCallback {
        override fun publicKeySPKI(): ByteArray = getPublicKeySpki(alias)

        override fun signDigest(digest: ByteArray?): ByteArray {
            val bytes = digest ?: throw IllegalArgumentException("digest is null")
            return signDigestNone(alias, bytes)
        }
    }

    private fun generateKeyPairInternal(
        alias: String,
        challenge: ByteArray,
        preferStrongBox: Boolean,
    ): Boolean {
        if (preferStrongBox && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            try {
                generateWithSpec(alias, challenge, strongBox = true)
                return true
            } catch (_: StrongBoxUnavailableException) {
            }
        }
        generateWithSpec(alias, challenge, strongBox = false)
        return false
    }

    private fun generateWithSpec(
        alias: String,
        challenge: ByteArray,
        strongBox: Boolean,
    ) {
        val builder = KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_SIGN)
            .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
            .setDigests(KeyProperties.DIGEST_SHA256, KeyProperties.DIGEST_NONE)
            .setAttestationChallenge(challenge)
        if (strongBox && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            builder.setIsStrongBoxBacked(true)
        }
        val generator = KeyPairGenerator.getInstance(KeyProperties.KEY_ALGORITHM_EC, providerName)
        generator.initialize(builder.build())
        generator.generateKeyPair()
    }

    private fun loadKeyStore(): KeyStore =
        KeyStore.getInstance(providerName).apply { load(null) }

    private fun loadPrivateKeyEntry(alias: String): KeyStore.PrivateKeyEntry {
        val keyStore = loadKeyStore()
        val entry = keyStore.getEntry(alias, null)
        return entry as? KeyStore.PrivateKeyEntry
            ?: throw IllegalStateException("alias $alias is not a PrivateKeyEntry")
    }

    companion object {
        const val ANDROID_KEYSTORE_PROVIDER = "AndroidKeyStore"
    }
}
