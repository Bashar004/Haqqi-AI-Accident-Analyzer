package com.insurance.ai.liabilityanalyzer.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.*;
import java.util.UUID;

@Service
@Slf4j
public class ImageStorageService {

    private final Path rootLocation;

    // حقن المسار من الإعدادات (أكثر مرونة)
    public ImageStorageService(@Value("${app.upload.dir:uploads}") String uploadDir) {
        this.rootLocation = Paths.get(uploadDir);
        try {
            Files.createDirectories(rootLocation);
            log.info("📁 Image storage initialized at: {}", rootLocation.toAbsolutePath());
        } catch (IOException e) {
            throw new RuntimeException("Could not initialize storage location", e);
        }
    }

    /**
     * حفظ ملف على القرص
     * @param file الملف المرفوع
     * @return اسم الملف الجديد (UUID_originalname)
     */
    public String store(MultipartFile file) {
        try {
            if (file.isEmpty()) {
                throw new RuntimeException("Cannot store empty file");
            }

            // إنشاء اسم فريد
            String originalFilename = file.getOriginalFilename();
            String extension = originalFilename != null && originalFilename.contains(".")
                    ? originalFilename.substring(originalFilename.lastIndexOf("."))
                    : ".jpg";

            String filename = UUID.randomUUID().toString() + extension;

            // الحفظ
            Path destinationFile = rootLocation.resolve(filename).normalize().toAbsolutePath();

            // التحقق من الأمان (Path Traversal Attack Prevention)
            if (!destinationFile.getParent().equals(rootLocation.toAbsolutePath())) {
                throw new RuntimeException("Cannot store file outside designated directory");
            }

            Files.copy(file.getInputStream(), destinationFile, StandardCopyOption.REPLACE_EXISTING);

            log.debug("✅ Stored file: {}", filename);
            return filename;

        } catch (IOException e) {
            log.error("❌ Failed to store file", e);
            throw new RuntimeException("Failed to store file: " + e.getMessage(), e);
        }
    }

    /**
     * تحميل ملف من القرص
     * @param filename اسم الملف
     * @return المسار الكامل
     */
    public Path load(String filename) {
        return rootLocation.resolve(filename).normalize();
    }

    /**
     * حذف ملف
     * @param filename اسم الملف
     */
    public void delete(String filename) {
        try {
            Path file = load(filename);
            Files.deleteIfExists(file);
            log.debug("🗑️ Deleted file: {}", filename);
        } catch (IOException e) {
            log.error("❌ Failed to delete file: {}", filename, e);
        }
    }
}