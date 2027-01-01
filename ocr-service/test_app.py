import io
import unittest
from unittest.mock import patch
from PIL import Image

from app import app


class OcrServiceTests(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()

    def test_health_endpoint(self):
        resp = self.client.get("/health")
        self.assertEqual(resp.status_code, 200)
        data = resp.get_json()
        self.assertEqual(data["status"], "OK")
        self.assertEqual(data["service"], "CyberShield OCR")

    def test_ocr_missing_image_returns_400(self):
        resp = self.client.post("/ocr", data={})
        self.assertEqual(resp.status_code, 400)
        self.assertIn("error", resp.get_json())

    @patch("app.pytesseract.image_to_string", return_value="URGENT: Verify OTP now")
    def test_ocr_extracts_text(self, mock_ocr):
        buf = io.BytesIO()
        Image.new("RGB", (60, 20), color="white").save(buf, format="PNG")
        buf.seek(0)

        resp = self.client.post(
            "/ocr",
            data={"image": (buf, "sample.png")},
            content_type="multipart/form-data",
        )
        self.assertEqual(resp.status_code, 200)
        data = resp.get_json()
        self.assertTrue(data["success"])
        self.assertEqual(data["text"], "URGENT: Verify OTP now")
        mock_ocr.assert_called_once()


if __name__ == "__main__":
    unittest.main()
