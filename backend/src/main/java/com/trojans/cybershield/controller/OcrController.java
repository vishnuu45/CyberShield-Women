package com.trojans.cybershield.controller;

import com.trojans.cybershield.service.OcrBridgeService;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.util.Map;

@RestController
@RequestMapping("/api/ocr")
public class OcrController {

    private final OcrBridgeService ocrBridgeService;

    public OcrController(OcrBridgeService ocrBridgeService) {
        this.ocrBridgeService = ocrBridgeService;
    }

    @PostMapping("/extract")
    public Map<String, String> extract(@RequestParam("file") MultipartFile file) throws IOException {
        String text = ocrBridgeService.extractText(file.getBytes(), file.getOriginalFilename());
        return Map.of("extractedText", text);
    }
}