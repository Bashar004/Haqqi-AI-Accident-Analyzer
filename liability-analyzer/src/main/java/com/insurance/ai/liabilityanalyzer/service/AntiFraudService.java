package com.insurance.ai.liabilityanalyzer.service;

import com.drew.imaging.ImageMetadataReader;
import com.drew.metadata.Metadata;
import com.drew.metadata.exif.ExifSubIFDDirectory;
import com.drew.metadata.exif.GpsDirectory;
import com.drew.lang.GeoLocation;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.InputStream;
import java.util.Date;
import java.util.concurrent.TimeUnit;

@Service
@Slf4j
public class AntiFraudService {

    // القواعد الصارمة:
    // 1. مسموح فرق مسافة 100 متر فقط (0.1 كم)
    private static final double MAX_DISTANCE_KM = 0.1;
    // 2. الصورة يجب ألا تكون أقدم من 30 دقيقة
    private static final long MAX_TIME_DIFF_MINUTES = 30;

    public void validateImageIntegrity(MultipartFile image, Double userLat, Double userLon) {
        try (InputStream inputStream = image.getInputStream()) {

            // 1. قراءة البيانات المخفية (Metadata)
            Metadata metadata = ImageMetadataReader.readMetadata(inputStream);

            // 2. التحقق من الموقع (هل الصورة ملتقطة في نفس مكان الحادث؟)
            verifyLocation(metadata, userLat, userLon);

            // 3. التحقق من الوقت (هل الصورة جديدة؟)
            verifyTimestamp(metadata);

            log.info("Image passed fraud check: {}", image.getOriginalFilename());

        } catch (Exception e) {
            log.error("Fraud Check Failed for image: {}", image.getOriginalFilename());
            // أي خطأ هنا يعني نرفض الصورة فوراً
            throw new RuntimeException("Fraud Detected: " + e.getMessage());
        }
    }

    private void verifyLocation(Metadata metadata, Double userLat, Double userLon) {
        GpsDirectory gpsDir = metadata.getFirstDirectoryOfType(GpsDirectory.class);

        // إذا الصورة ما فيها GPS (مثلاً مأخوذة من واتساب أو سكرين شوت) -> ارفضها
        if (gpsDir == null || gpsDir.getGeoLocation() == null) {
            throw new RuntimeException("Image lacks GPS data. Please use the in-app camera.");
        }

        GeoLocation imageLoc = gpsDir.getGeoLocation();
        double distance = calculateDistance(userLat, userLon, imageLoc.getLatitude(), imageLoc.getLongitude());

        if (distance > MAX_DISTANCE_KM) {
            throw new RuntimeException("Location Mismatch: You are too far from where the photo was taken.");
        }
    }

    private void verifyTimestamp(Metadata metadata) {
        ExifSubIFDDirectory timeDir = metadata.getFirstDirectoryOfType(ExifSubIFDDirectory.class);

        if (timeDir == null || timeDir.getDate(ExifSubIFDDirectory.TAG_DATETIME_ORIGINAL) == null) {
            throw new RuntimeException("Time data missing. Cannot verify image freshness.");
        }

        Date imageDate = timeDir.getDate(ExifSubIFDDirectory.TAG_DATETIME_ORIGINAL);
        Date now = new Date();

        long diffInMillis = Math.abs(now.getTime() - imageDate.getTime());
        long diffInMinutes = TimeUnit.MILLISECONDS.toMinutes(diffInMillis);

        if (diffInMinutes > MAX_TIME_DIFF_MINUTES) {
            throw new RuntimeException("Image is too old (" + diffInMinutes + " mins). Take a new photo.");
        }
    }

    // دالة حساب المسافة (Haversine Formula)
    private double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
        final int R = 6371; // Earth radius in km
        double latDistance = Math.toRadians(lat2 - lat1);
        double lonDistance = Math.toRadians(lon2 - lon1);
        double a = Math.sin(latDistance / 2) * Math.sin(latDistance / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(lonDistance / 2) * Math.sin(lonDistance / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return R * c;
    }
}
