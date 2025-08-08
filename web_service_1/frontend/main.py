from flask import Flask, render_template, request, redirect
import requests
import os

app = Flask(__name__)
API_URL = f"http://backend_{os.environ.get('SERVICE_NAME')}:5000/api/users"  # Backend API URL

@app.route('/')
def index():
    response = requests.get(API_URL)
    users = response.json()
    return render_template('index.html', users=users)

@app.route('/add', methods=['POST'])
def add_user():
    name = request.form['name']
    email = request.form['email']
    requests.post(API_URL, json={"name": name, "email": email})
    return redirect('/')

@app.route('/update/<int:user_id>', methods=['POST'])
def update_user(user_id):
    name = request.form['name']
    email = request.form['email']
    requests.put(f"{API_URL}/{user_id}", json={"name": name, "email": email})
    return redirect('/')

@app.route('/delete/<int:user_id>')
def delete_user(user_id):
    requests.delete(f"{API_URL}/{user_id}")
    return redirect('/')

if __name__ == '__main__':
    app.run(host="0.0.0.0", port=5000, debug=True)
