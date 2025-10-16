from flask import Flask, request, jsonify
import requests
from models.resume import parse_resume_from_bytes
from pymongo import MongoClient
from bson import ObjectId
from datetime import datetime

app = Flask(__name__)

MONGO_URI = "YOUR_MONGODB_ATLAS_URI"
client = MongoClient(MONGO_URI)
db = client["YourDatabaseName"]
users_collection = db["Users"]


@app.route("/resume", methods=["POST"])
def parse_resume_from_url():
    data = request.get_json()
    if not data or "resume" not in data or "userId" not in data:
        return jsonify({"error": "Missing 'resume' or 'userId'"}), 400

    resume_url = data["resume"]
    user_id = data["userId"]

    try:
        response = requests.get(resume_url)
        if response.status_code != 200:
            return jsonify({"error": "Failed to fetch resume from URL"}), 400

        # Parse directly from bytes
        parsed_data = parse_resume_from_bytes(response.content)

        # Prepare new resume entry
        resume_entry = {
            "resumeLink": resume_url,
            "parsedData": parsed_data,
            "uploadedAt": datetime.utcnow(),
        }

        result = users_collection.update_one(
            {"_id": ObjectId(user_id)},
            {"$push": {"resumes": resume_entry}},
        )

        if result.matched_count == 0:
            return jsonify({"error": "User not found"}), 404

        return jsonify({
            "message": "Resume parsed and stored successfully",
            "parsedData": parsed_data,
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500


if __name__ == "__main__":
    app.run(debug=True, port=5000)
