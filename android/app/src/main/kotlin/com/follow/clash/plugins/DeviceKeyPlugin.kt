package com.follow.clash.plugins

import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyInfo
import android.security.keystore.KeyProperties
import com.follow.clash.common.Components
import com.follow.clash.common.GlobalState
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result
import java.security.KeyFactory
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.PrivateKey
import java.security.Signature
import java.security.spec.ECGenParameterSpec
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

class DeviceKeyPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {

    private lateinit var channel: MethodChannel

    private lateinit var scope: CoroutineScope

    private lateinit var appContext: Context

    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        appContext = flutterPluginBinding.applicationContext
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
        channel = MethodChannel(
            flutterPluginBinding.binaryMessenger,
            "${Components.PACKAGE_NAME}/device_key",
        )
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "hasKey" -> {
                val alias = call.argument<String>("alias")
                if (alias == null) {
                    result.error(ERROR_CODE, "alias is required", null)
                    return
                }
                run(result) { loadKeyStore().containsAlias(alias) }
            }

            "generateAttestedKey" -> {
                val alias = call.argument<String>("alias")
                val challenge = call.argument<ByteArray>("challenge")
                if (alias == null || challenge == null) {
                    result.error(ERROR_CODE, "alias and challenge are required", null)
                    return
                }
                run(result) { generateAttestedKey(alias, challenge) }
            }

            "publicKey" -> {
                val alias = call.argument<String>("alias")
                if (alias == null) {
                    result.error(ERROR_CODE, "alias is required", null)
                    return
                }
                // Reads the bound key only; never creates or replaces it.
                run(result) {
                    val certificate = loadKeyStore().getCertificate(alias)
                        ?: throw IllegalStateException("no device key for $alias")
                    requireNotNull(certificate.publicKey?.encoded) {
                        "no encoded public key for $alias"
                    }
                }
            }

            "signMessageSha256" -> {
                val alias = call.argument<String>("alias")
                val message = call.argument<ByteArray>("message")
                if (alias == null || message == null) {
                    result.error(ERROR_CODE, "alias and message are required", null)
                    return
                }
                run(result) { signMessageSha256(alias, message) }
            }

            "deleteKey" -> {
                val alias = call.argument<String>("alias")
                if (alias == null) {
                    result.error(ERROR_CODE, "alias is required", null)
                    return
                }
                run(result) {
                    loadKeyStore().deleteEntry(alias)
                    true
                }
            }

            "sealedCacheKey" -> {
                val alias = call.argument<String>("alias")
                if (alias == null) {
                    result.error(ERROR_CODE, "alias is required", null)
                    return
                }
                run(result) { SealedCacheKeyStore.obtain(appContext, alias) }
            }

            else -> result.notImplemented()
        }
    }

    private fun generateAttestedKey(alias: String, challenge: ByteArray): Map<String, Any> {
        val keyStore = loadKeyStore()
        if (keyStore.containsAlias(alias)) {
            keyStore.deleteEntry(alias)
        }

        var strongBox = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            try {
                generateKeyPair(alias, challenge, strongBox = true)
                strongBox = true
            } catch (_: Exception) {
                runCatching { keyStore.deleteEntry(alias) }
                generateKeyPair(alias, challenge, strongBox = false)
                strongBox = false
            }
        } else {
            generateKeyPair(alias, challenge, strongBox = false)
        }

        val certificate = requireNotNull(keyStore.getCertificate(alias)) {
            "Android Keystore did not return a certificate for $alias"
        }
        val spki = requireNotNull(certificate.publicKey?.encoded) {
            "Android Keystore did not return an encoded public key for $alias"
        }
        val chain = keyStore.getCertificateChain(alias)?.map { it.encoded }.orEmpty()
        return mapOf(
            "spki" to spki,
            "chain" to chain,
            "strongBox" to strongBox,
            "level" to securityLevel(alias, strongBox),
        )
    }

    private fun generateKeyPair(alias: String, challenge: ByteArray, strongBox: Boolean) {
        val generator = KeyPairGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_EC,
            ANDROID_KEYSTORE,
        )
        val builder = KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_SIGN)
            .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
            .setDigests(KeyProperties.DIGEST_SHA256, KeyProperties.DIGEST_NONE)
            .setAttestationChallenge(challenge)
        if (strongBox && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            builder.setIsStrongBoxBacked(true)
        }
        generator.initialize(builder.build())
        generator.generateKeyPair()
    }

    private fun signMessageSha256(alias: String, message: ByteArray): ByteArray {
        val privateKey = loadKeyStore().getKey(alias, null) as? PrivateKey
            ?: throw IllegalStateException("no device key for $alias")
        val signature = Signature.getInstance("SHA256withECDSA")
        signature.initSign(privateKey)
        signature.update(message)
        return signature.sign()
    }

    private fun securityLevel(alias: String, strongBox: Boolean): String {
        val privateKey = loadKeyStore().getKey(alias, null) as? PrivateKey
            ?: return if (strongBox) LEVEL_STRONGBOX else LEVEL_TEE
        return try {
            val factory = KeyFactory.getInstance(
                KeyProperties.KEY_ALGORITHM_EC,
                ANDROID_KEYSTORE,
            )
            val info = factory.getKeySpec(privateKey, KeyInfo::class.java) as KeyInfo
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                when (info.securityLevel) {
                    KeyProperties.SECURITY_LEVEL_STRONGBOX -> LEVEL_STRONGBOX
                    KeyProperties.SECURITY_LEVEL_TRUSTED_ENVIRONMENT -> LEVEL_TEE
                    else -> LEVEL_SOFTWARE
                }
            } else {
                when {
                    strongBox -> LEVEL_STRONGBOX
                    info.isInsideSecureHardware -> LEVEL_TEE
                    else -> LEVEL_SOFTWARE
                }
            }
        } catch (_: Exception) {
            LEVEL_SOFTWARE
        }
    }

    private fun loadKeyStore(): KeyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply {
        load(null)
    }

    private fun run(result: Result, block: () -> Any?) {
        scope.launch(Dispatchers.IO) {
            try {
                val value = block()
                mainHandler.post { result.success(value) }
            } catch (error: Exception) {
                GlobalState.log("Device key operation failed: $error")
                val message = error.message ?: error.javaClass.simpleName
                mainHandler.post { result.error(ERROR_CODE, message, null) }
            }
        }
    }

    private companion object {
        const val ANDROID_KEYSTORE = "AndroidKeyStore"
        const val ERROR_CODE = "device_key_error"
        const val LEVEL_STRONGBOX = "strongbox"
        const val LEVEL_TEE = "tee"
        const val LEVEL_SOFTWARE = "software"
    }
}
