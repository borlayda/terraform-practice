from flask import Flask, render_template, request, redirect
import requests
import os

app = Flask(__name__)
API_URL = f"http://backend_{os.environ.get('SERVICE_NAME')}:5000/api/notes"

@app.route('/')
def index():
    res = requests.get(API_URL)
    notes = res.json()
    return render_template("index.html", notes=notes)

@app.route('/add', methods=['POST'])
def add_note():
    title = request.form['title']
    content = request.form['content']
    requests.post(API_URL, json={"title": title, "content": content})
    return redirect('/')

@app.route('/update/<int:note_id>', methods=['POST'])
def update_note(note_id):
    title = request.form['title']
    content = request.form['content']
    requests.put(f"{API_URL}/{note_id}", json={"title": title, "content": content})
    return redirect('/')

@app.route('/delete/<int:note_id>')
def delete_note(note_id):
    requests.delete(f"{API_URL}/{note_id}")
    return redirect('/')

if __name__ == '__main__':
    app.run(host="0.0.0.0", port=5000, debug=True)
