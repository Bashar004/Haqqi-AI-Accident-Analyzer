package com.insurance.ai.liabilityanalyzer.service;

import com.insurance.ai.liabilityanalyzer.dto.AIReportResponse;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestClient;
import org.springframework.web.multipart.MultipartFile;

import java.util.*;

@Service
@Slf4j
public class GeminiService {

    @Value("${gemini.api.key}")
    private String apiKey;

    @Value("${gemini.api.url}")
    private String apiUrl;

    private final RestClient restClient;
    private final ObjectMapper objectMapper;

    public GeminiService() {
        this.restClient = RestClient.create();
        this.objectMapper = new ObjectMapper();
    }

    /**
     * تحليل صور الحادث باستخدام Gemini AI
     */
    public AIReportResponse analyzeAccidentImages(List<MultipartFile> images) {
        try {
            log.info("🚀 Sending {} images to Gemini AI (Arabic Analysis)...", images.size());

            // 1. بناء هيكل الطلب مع البرومبت المحسن
            Map<String, Object> requestBody = buildRequestPayload(images);

            // 2. إرسال الطلب لـ Google Gemini
            String response = restClient.post()
                    .uri(apiUrl + "?key=" + apiKey)
                    .header("Content-Type", "application/json")
                    .body(requestBody)
                    .retrieve()
                    .body(String.class);

            // 3. استخراج النص الخام
            String rawText = extractTextFromGeminiResponse(response);

            // 4. تنظيف النص وتحويله لكائن جافا
            return parseJsonToDto(rawText);

        } catch (HttpClientErrorException.NotFound e) {
            log.error("❌ Model not found: {}", e.getResponseBodyAsString());
            throw new RuntimeException("Gemini Model not found. Check API URL in application.properties.");
        } catch (HttpClientErrorException e) {
            log.error("❌ API Error: {}", e.getStatusCode());
            throw new RuntimeException("AI Error: " + e.getStatusCode());
        } catch (Exception e) {
            log.error("❌ System Error", e);
            throw new RuntimeException("Analysis Failed: " + e.getMessage());
        }
    }

    /**
     * بناء الـ Payload (البرومبت + الصور)
     */
    private Map<String, Object> buildRequestPayload(List<MultipartFile> images) throws Exception {
        Map<String, Object> requestBody = new HashMap<>();
        List<Map<String, Object>> contents = new ArrayList<>();
        Map<String, Object> content = new HashMap<>();
        List<Map<String, Object>> parts = new ArrayList<>();

        // --- البرومبت المحسّن (القانون الأردني + تعليمات JSON الصارمة) ---
        Map<String, Object> textPart = new HashMap<>();
        textPart.put("text", """
        You are a Jordanian traffic accident investigator.
        Analyze these images based on Jordanian Traffic Law No. 49 of 2008.
        
        **CRITICAL INSTRUCTION - READ CAREFULLY:**
        
        You MUST return ONLY a JSON object with these EXACT English keys:
        - accident_description
        - vehicles
        - liability_assessment
        
        **DO NOT** use Arabic keys. **DO NOT** translate the keys to Arabic.
        The **keys** must be in English. The **values** must be in Arabic.
        
        **Identification Rules (IMPORTANT):**
        - When identifying vehicles in `vehicle_id`, you MUST combine: **Color + Make + Model**.
        - Example: instead of just "السيارة الأولى", write "تويوتا كامري بيضاء" or "هيونداي هونداي أيونيك فضي".
        - This is crucial to distinguish vehicles if they look similar.
        
        **Example of CORRECT format:**
        {
          "accident_description": "وصف الحادث بالعربي",
          "vehicles": [
            {
              "vehicle_id": "تويوتا بريوس بيضاء",  <-- Notice: Color + Make
              "damage_description": "ضرر في الصدام الأمامي",
              "damage_severity": "بليغ"
            },
            {
              "vehicle_id": "كيا سيفيا حمراء",      <-- Notice: Color + Make
              "damage_description": "خدوش في الباب الأيمن",
              "damage_severity": "طفيف"
            }
          ],
          "liability_assessment": {
            "at_fault_party": "كيا سيفيا حمراء",
            "reasoning": "لم تعطِ الأولوية حسب المادة 44",
            "confidence": "High"
          }
        }
        
        **Jordanian Traffic Rules:**
        1. Rear-end collision → Rear vehicle is at fault (Article 52)
        2. Roundabouts → Priority to vehicle inside (Article 45)
        3. Lane change → Changing vehicle is at fault (Article 48)
        4. Intersections → Priority to right if uncontrolled (Article 44)
        
        **RETURN ONLY THE JSON OBJECT. NO MARKDOWN. NO EXTRA TEXT.**
        """);
        parts.add(textPart);

        // --- إضافة الصور ---
        for (MultipartFile img : images) {
            Map<String, Object> imagePart = new HashMap<>();
            Map<String, Object> inlineData = new HashMap<>();

            String mimeType = img.getContentType();
            if (mimeType == null || mimeType.isEmpty()) {
                mimeType = "image/jpeg";
            }

            inlineData.put("mime_type", mimeType);
            inlineData.put("data", Base64.getEncoder().encodeToString(img.getBytes()));

            imagePart.put("inline_data", inlineData);
            parts.add(imagePart);
        }

        content.put("parts", parts);
        contents.add(content);
        requestBody.put("contents", contents);

        return requestBody;
    }

    private String extractTextFromGeminiResponse(String jsonResponse) throws Exception {
        JsonNode root = objectMapper.readTree(jsonResponse);
        return root.path("candidates").get(0)
                .path("content").path("parts").get(0)
                .path("text").asText();
    }

    /**
     * تنظيف وتحويل النص إلى كائن DTO
     */
    private AIReportResponse parseJsonToDto(String jsonText) {
        try {
            String cleanedJson = jsonText.trim();

            // تنظيف علامات الماركداون (Clean Markdown)
            if (cleanedJson.startsWith("```json")) {
                cleanedJson = cleanedJson.substring(7);
            } else if (cleanedJson.startsWith("```")) {
                cleanedJson = cleanedJson.substring(3);
            }

            if (cleanedJson.endsWith("```")) {
                cleanedJson = cleanedJson.substring(0, cleanedJson.length() - 3);
            }

            // تنظيف المسافات الزائدة
            cleanedJson = cleanedJson.trim();

            return objectMapper.readValue(cleanedJson, AIReportResponse.class);

        } catch (Exception e) {
            log.error("JSON Parse Error: {}", jsonText);
            throw new RuntimeException("Invalid JSON from AI: " + e.getMessage());
        }
    }
}