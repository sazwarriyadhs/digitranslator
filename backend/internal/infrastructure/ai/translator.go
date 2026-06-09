package ai

import (
    "bytes"
    "encoding/json"
    "fmt"
    "io"
    "net/http"
    "strings"
    "time"
)

type Translator interface {
    Translate(text, sourceLang, targetLang string) (string, error)
}

type AIService interface {
    TranslateWithContext(text, context, toneMode string) (string, error)
    DetectLanguage(text string) (string, error)
    DetectEmotion(audioData []byte) (string, error)
}

// LibreTranslate Client
type LibreTranslateClient struct {
    baseURL string
    client  *http.Client
}

func NewLibreTranslateClient(baseURL string) *LibreTranslateClient {
    return &LibreTranslateClient{
        baseURL: baseURL,
        client: &http.Client{
            Timeout: 30 * time.Second,
        },
    }
}

func (c *LibreTranslateClient) Translate(text, sourceLang, targetLang string) (string, error) {
    url := fmt.Sprintf("%s/translate", c.baseURL)
    
    requestBody := map[string]interface{}{
        "q":      text,
        "source": sourceLang,
        "target": targetLang,
        "format": "text",
    }
    
    jsonData, err := json.Marshal(requestBody)
    if err != nil {
        return "", fmt.Errorf("failed to marshal request: %w", err)
    }
    
    resp, err := c.client.Post(url, "application/json", bytes.NewBuffer(jsonData))
    if err != nil {
        return "", fmt.Errorf("failed to call LibreTranslate: %w", err)
    }
    defer resp.Body.Close()
    
    body, err := io.ReadAll(resp.Body)
    if err != nil {
        return "", fmt.Errorf("failed to read response: %w", err)
    }
    
    var result struct {
        TranslatedText string `json:"translatedText"`
    }
    
    if err := json.Unmarshal(body, &result); err != nil {
        return "", fmt.Errorf("failed to parse response: %w", err)
    }
    
    return result.TranslatedText, nil
}

// Mock Translator
type MockTranslator struct{}

func NewMockTranslator() *MockTranslator {
    return &MockTranslator{}
}

func (m *MockTranslator) Translate(text, sourceLang, targetLang string) (string, error) {
    return fmt.Sprintf("[MOCK] %s → %s: %s", sourceLang, targetLang, text), nil
}

// Advanced AI Service
type AdvancedAIService struct {
    libreURL string
    client   *http.Client
}

func NewAdvancedAIService(libreURL string) *AdvancedAIService {
    return &AdvancedAIService{
        libreURL: libreURL,
        client: &http.Client{Timeout: 30 * time.Second},
    }
}

func (s *AdvancedAIService) TranslateWithContext(text, context, toneMode string) (string, error) {
    enhancedText := text
    
    if context != "" {
        enhancedText = fmt.Sprintf("[Context: %s] %s", context, text)
    }
    
    switch toneMode {
    case "formal":
        enhancedText = fmt.Sprintf("(Formal) %s", enhancedText)
    case "casual":
        enhancedText = fmt.Sprintf("(Casual) %s", enhancedText)
    case "business":
        enhancedText = fmt.Sprintf("(Business) %s", enhancedText)
    }
    
    // If no LibreTranslate, use mock
    if s.libreURL == "" {
        return fmt.Sprintf("[MOCK with context] %s", enhancedText), nil
    }
    
    url := fmt.Sprintf("%s/translate", s.libreURL)
    requestBody := map[string]interface{}{
        "q":      enhancedText,
        "source": "en",
        "target": "id",
        "format": "text",
    }
    
    jsonData, _ := json.Marshal(requestBody)
    resp, err := s.client.Post(url, "application/json", bytes.NewBuffer(jsonData))
    if err != nil {
        return fmt.Sprintf("[Fallback] %s", enhancedText), nil
    }
    defer resp.Body.Close()
    
    body, _ := io.ReadAll(resp.Body)
    var result struct {
        TranslatedText string `json:"translatedText"`
    }
    json.Unmarshal(body, &result)
    
    if result.TranslatedText == "" {
        return fmt.Sprintf("[Fallback] %s", enhancedText), nil
    }
    
    return result.TranslatedText, nil
}

func (s *AdvancedAIService) DetectLanguage(text string) (string, error) {
    if strings.ContainsAny(text, "abcdefghijklmnopqrstuvwxyz") {
        indonesianMarkers := []string{"nya", "pun", "lah", "kah", "ku", "mu"}
        for _, marker := range indonesianMarkers {
            if strings.Contains(strings.ToLower(text), marker) {
                return "id", nil
            }
        }
        return "en", nil
    }
    
    if strings.ContainsAny(text, "あいうえおかきくけこ") {
        return "ja", nil
    }
    
    if strings.ContainsAny(text, "你好世界") {
        return "zh", nil
    }
    
    return "id", nil
}

func (s *AdvancedAIService) DetectEmotion(audioData []byte) (string, error) {
    // Simplified emotion detection
    var avgAmplitude float64
    for i := 0; i < len(audioData) && i < 1000; i++ {
        avgAmplitude += float64(audioData[i])
    }
    if len(audioData) > 0 {
        avgAmplitude /= float64(min(1000, len(audioData)))
    }
    
    energy := avgAmplitude / 255.0
    
    if energy > 0.7 {
        return "excited", nil
    } else if energy < 0.3 {
        return "sad", nil
    } else if energy > 0.8 {
        return "angry", nil
    }
    
    return "neutral", nil
}

func min(a, b int) int {
    if a < b {
        return a
    }
    return b
}
