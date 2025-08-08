from flask import Flask, request, jsonify
from models import get_db, init_db

app = Flask(__name__)
init_db()

@app.route('/api/notes', methods=['GET'])
def get_notes():
    conn = get_db()
    cursor = conn.cursor()
    notes = cursor.execute("SELECT id, title, content FROM notes").fetchall()
    conn.close()
    return jsonify([{"id": n[0], "title": n[1], "content": n[2]} for n in notes])

@app.route('/api/notes', methods=['POST'])
def create_note():
    data = request.json
    conn = get_db()
    cursor = conn.cursor()
    cursor.execute("INSERT INTO notes (title, content) VALUES (?, ?)", (data['title'], data['content']))
    conn.commit()
    conn.close()
    return jsonify({"message": "Note created"}), 201

@app.route('/api/notes/<int:note_id>', methods=['PUT'])
def update_note(note_id):
    data = request.json
    conn = get_db()
    cursor = conn.cursor()
    cursor.execute("UPDATE notes SET title = ?, content = ? WHERE id = ?", (data['title'], data['content'], note_id))
    conn.commit()
    conn.close()
    return jsonify({"message": "Note updated"})

@app.route('/api/notes/<int:note_id>', methods=['DELETE'])
def delete_note(note_id):
    conn = get_db()
    cursor = conn.cursor()
    cursor.execute("DELETE FROM notes WHERE id = ?", (note_id,))
    conn.commit()
    conn.close()
    return jsonify({"message": "Note deleted"})

if __name__ == '__main__':
    app.run(host="0.0.0.0", port=5000, debug=True)
