import io
import os
from flask import Flask, request, jsonify
from flask_cors import CORS
import pytesseract
from PIL import Image

app = Flask(__name__)
CORS(app)


@app.route("/health", methods=["GET"])
def health():
    return jsonify({
        "status": "OK",
        "service": "CyberShield OCR"
    })


@app.route("/ocr", methods=["POST"])
def ocr():
    try:
        if "image" not in request.files:
            return jsonify({
                "error": "No image provided"
            }), 400

        image_file = request.files["image"]
        image = Image.open(io.BytesIO(image_file.read()))
        text = pytesseract.image_to_string(image)

        return jsonify({
            "success": True,
            "text": text
        })

    except Exception as e:
        return jsonify({
            "success": False,
            "error": str(e)
        }), 500


if __name__ == "__main__":
    host = os.environ.get("OCR_HOST", "0.0.0.0")
    port = int(os.environ.get("OCR_PORT", "5000"))
    app.run(host=host, port=port, debug=False)
