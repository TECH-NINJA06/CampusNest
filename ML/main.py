from flask import Flask, request, jsonify
import os
import requests
from models.resume import parse_resume

app = Flask(__name__)

TEMP_PDF_PATH = "temp_resume.pdf"

@app.route("/")
def index():
    return "Resume Parser API is running."


@app.route("/resume", methods=["POST"])
def parse_resume_from_url():
    data = request.get_json()

    if not data or "resume" not in data:
        return jsonify({"error": "Missing 'resume' in JSON body"}), 400

    resume = data["resume"]

    try:
        response = requests.get(resume)
        if response.status_code != 200:
            return jsonify({"error": "Failed to fetch resume from URL"}), 400

        with open(TEMP_PDF_PATH, "wb") as f:
            f.write(response.content)

        result = parse_resume(TEMP_PDF_PATH)
        os.remove(TEMP_PDF_PATH)

        return jsonify(result)

    except Exception as e:
        return jsonify({"error": str(e)}), 500


if __name__ == "__main__":
    app.run(debug=True, port=5000)
