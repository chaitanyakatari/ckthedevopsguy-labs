import os

from flask import Flask

app = Flask(__name__)


@app.get("/orders")
def orders():
    version = os.environ.get("APP_VERSION", "dev")
    return {"orders": [101, 102, 103], "version": version}
