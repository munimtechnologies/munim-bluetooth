package com.munimbluetooth

import android.os.Build
import java.lang.reflect.InvocationTargetException

/**
 * Minor SDK releases, which SDK_INT alone cannot tell apart, and calls to
 * public APIs newer than the compileSdk (37.0) this package builds against.
 */
internal object ApiLevel {
    /** Android 17. Build.VERSION_CODES.CINNAMON_BUN on compileSdk 37. */
    const val CINNAMON_BUN = 37

    /** Android 17 QPR2 as SDK_INT_FULL: major * 100000 + minor. */
    private const val CINNAMON_BUN_2_FULL = 37 * 100_000 + 2

    /** Android 16 QPR2 (API 36.1). */
    fun isAtLeast36_1(): Boolean {
        return Build.VERSION.SDK_INT >= CINNAMON_BUN ||
            (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA &&
                Build.VERSION.SDK_INT_FULL >= Build.VERSION_CODES_FULL.BAKLAVA_1)
    }

    /** Android 17 QPR2 (API 37.2). */
    fun isAtLeast37_2(): Boolean {
        return Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA &&
            Build.VERSION.SDK_INT_FULL >= CINNAMON_BUN_2_FULL
    }

    /** Calls a public method by name, rethrowing what the method itself threw. */
    fun call(target: Any, name: String, vararg arguments: Int): Any? {
        val types = Array<Class<*>>(arguments.size) { Int::class.javaPrimitiveType!! }
        return try {
            target.javaClass.getMethod(name, *types).invoke(target, *arguments.toTypedArray())
        } catch (error: InvocationTargetException) {
            throw error.targetException
        }
    }
}
