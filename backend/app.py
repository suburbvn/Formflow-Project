import os
from datetime import datetime, timezone
from flask import Flask, jsonify, request
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy.exc import SQLAlchemyError

app = Flask(__name__)
app.config['SQLALCHEMY_DATABASE_URI'] = os.environ.get('DATABASE_URL', 'sqlite:///formflow.db')
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False
db = SQLAlchemy(app)
VERSION = os.environ.get('APP_VERSION', 'local-dev')

class Submission(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(254), nullable=False)
    message = db.Column(db.Text, nullable=False)
    created_at = db.Column(db.DateTime(timezone=True), default=lambda: datetime.now(timezone.utc), nullable=False)

    def to_dict(self):
        return {'id': self.id, 'name': self.name, 'email': self.email,
                'message': self.message, 'created_at': self.created_at.isoformat() + 'Z'}

@app.get('/api/health')
def health():
    try:
        db.session.execute(db.text('SELECT 1'))
        return jsonify(status='ok', version=VERSION, database='connected')
    except SQLAlchemyError:
        return jsonify(status='error', version=VERSION, database='unavailable'), 503

@app.get('/api/version')
def version():
    return jsonify(version=VERSION)

@app.route('/api/submissions', methods=['GET', 'POST'])
def submissions():
    if request.method == 'GET':
        records = db.session.execute(db.select(Submission).order_by(Submission.id.desc()).limit(50)).scalars().all()
        return jsonify([item.to_dict() for item in records])
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify(error='Send a JSON object'), 400
    name = str(data.get('name') or '').strip()
    email = str(data.get('email') or '').strip()
    message = str(data.get('message') or '').strip()
    if not (1 <= len(name) <= 100 and 3 <= len(email) <= 254 and '@' in email and 1 <= len(message) <= 2000):
        return jsonify(error='Enter a name, valid email and message (max 2000 characters).'), 400
    item = Submission(name=name, email=email, message=message)
    db.session.add(item)
    db.session.commit()
    return jsonify(message='Submission saved', submission=item.to_dict()), 201

with app.app_context():
    db.create_all()

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
