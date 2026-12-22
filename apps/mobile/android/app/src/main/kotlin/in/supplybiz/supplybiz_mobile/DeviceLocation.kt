package `in`.supplybiz.supplybiz_mobile

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.location.Geocoder
import android.location.Address
import android.os.Build
import java.util.Locale
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

/** Foreground, user-initiated fix only. Never returns stale last-known locations. */
class DeviceLocation(private val activity: Activity) : LocationListener {
    companion object { const val PERMISSION = 25025 }
    private val manager = activity.getSystemService(Context.LOCATION_SERVICE) as LocationManager
    private val handler = Handler(Looper.getMainLooper())
    private var pending: MethodChannel.Result? = null
    private val timeout = Runnable { fail("LOCATION_UNAVAILABLE") }
    private fun allowed() = activity.checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED ||
        activity.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED

    fun current(result: MethodChannel.Result) {
        if (pending != null) { result.error("LOCATION_BUSY", null, null); return }
        pending = result
        if (!allowed()) activity.requestPermissions(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION), PERMISSION)
        else locate()
    }
    fun permissionResult() {
        if (pending == null) return
        if (allowed()) locate() else fail("LOCATION_DENIED")
    }
    private fun locate() {
        try {
            val providers = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER).filter { manager.isProviderEnabled(it) }
            if (providers.isEmpty()) { fail("LOCATION_UNAVAILABLE"); return }
            handler.postDelayed(timeout, 20000)
            providers.forEach { manager.requestLocationUpdates(it, 0L, 0f, this, Looper.getMainLooper()) }
        } catch (_: Exception) { fail("LOCATION_UNAVAILABLE") }
    }
    override fun onLocationChanged(location: Location) {
        val result = pending ?: return
        cleanup()
        result.success(mapOf("latitude" to location.latitude, "longitude" to location.longitude))
    }
    @Deprecated("Legacy location callback")
    override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
    override fun onProviderEnabled(provider: String) {}
    override fun onProviderDisabled(provider: String) {}
    private fun cleanup() {
        pending = null
        handler.removeCallbacks(timeout)
        try { manager.removeUpdates(this) } catch (_: Exception) {}
    }
    private fun fail(code: String) { val result = pending; cleanup(); result?.error(code, null, null) }
    private var searchResult: MethodChannel.Result? = null
    private val searchTimeout = Runnable {
        val result = searchResult
        searchResult = null
        result?.error("GEOCODER_UNAVAILABLE", null, null)
    }

    fun search(query: String, result: MethodChannel.Result, pincode: String? = null) {
        if (query.length !in 5..500 || !Geocoder.isPresent() ||
            (pincode != null && !Regex("^[1-9][0-9]{5}$").matches(pincode))) {
            result.error("GEOCODER_UNAVAILABLE", null, null); return
        }
        if (searchResult != null) { result.error("LOCATION_BUSY", null, null); return }
        searchResult = result
        handler.postDelayed(searchTimeout, 14000)
        val geocoder = Geocoder(activity.applicationContext, Locale.ENGLISH)
        try {
            if (Build.VERSION.SDK_INT >= 33) {
                geocoder.getFromLocationName(query, 5, object : Geocoder.GeocodeListener {
                    override fun onGeocode(addresses: MutableList<Address>) {
                        finishSearch(result, addresses, query, pincode)
                    }
                    override fun onError(errorMessage: String?) {
                        finishSearch(result, null, query, pincode)
                    }
                })
            } else {
                // Older devices have a blocking API; never run it on the UI thread.
                Thread {
                    try {
                        @Suppress("DEPRECATION")
                        val rows = geocoder.getFromLocationName(query, 5).orEmpty()
                        finishSearch(result, rows, query, pincode)
                    } catch (_: Exception) { finishSearch(result, null, query, pincode) }
                }.start()
            }
        } catch (_: Exception) { finishSearch(result, null, query, pincode) }
    }

    private fun finishSearch(result: MethodChannel.Result, addresses: List<Address>?, query: String, pincode: String?) {
        val rows = addresses?.take(5)?.filter { it.hasLatitude() && it.hasLongitude() &&
            it.latitude.isFinite() && it.longitude.isFinite() &&
            it.latitude in -90.0..90.0 && it.longitude in -180.0..180.0 &&
            (pincode == null || (it.countryCode.equals("IN", ignoreCase = true) &&
                it.postalCode?.trim() == pincode && !it.locality.isNullOrBlank())) }
            ?.map { mapOf("label" to (it.getAddressLine(0) ?: query),
                "latitude" to it.latitude, "longitude" to it.longitude,
                "city" to it.locality, "state" to it.adminArea,
                "pincode" to it.postalCode, "countryCode" to it.countryCode) }
        handler.post {
            if (searchResult === result) {
                searchResult = null
                handler.removeCallbacks(searchTimeout)
                if (rows == null) result.error("GEOCODER_UNAVAILABLE", null, null)
                else result.success(rows)
            }
        }
    }

    fun map(latitude: Double?, longitude: Double?, result: MethodChannel.Result) {
        if (latitude == null || longitude == null || !latitude.isFinite() ||
            !longitude.isFinite() || latitude !in -90.0..90.0 || longitude !in -180.0..180.0) {
            result.success(false); return
        }
        try {
            val point = "$latitude,$longitude"
            activity.startActivity(Intent(Intent.ACTION_VIEW,
                Uri.parse("geo:$point?q=$point")))
            result.success(true)
        } catch (_: Exception) { result.success(false) }
    }

    fun dispose() {
        fail("LOCATION_CANCELLED")
        val result = searchResult
        searchResult = null
        handler.removeCallbacks(searchTimeout)
        result?.error("LOCATION_CANCELLED", null, null)
    }
}
