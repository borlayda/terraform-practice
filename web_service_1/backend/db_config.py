import os
import mysql.connector

def get_db_connection():
    return mysql.connector.connect(
        host=f"db_{os.environ.get('SERVICE_NAME')}",
        user='root',
        password=os.environ.get("MYSQL_ROOT_PASSWORD"),
        database='userdb'
    )


db_conn = mysql.connector.connect(
        host=f"db_{os.environ.get('SERVICE_NAME')}",
        user='root',
        password=os.environ.get("MYSQL_ROOT_PASSWORD"),
    )
cur = db_conn.cursor()
cur.execute("SHOW DATABASES")
dbs = [i[0] for i in list(cur)]
print(dbs)
if "userdb" not in dbs:
    cur = db_conn.cursor()
    cur.execute("""CREATE DATABASE userdb;
    USE userdb;
    
    CREATE TABLE users (
      id INT AUTO_INCREMENT PRIMARY KEY,
      name VARCHAR(100),
      email VARCHAR(100)
    );""")