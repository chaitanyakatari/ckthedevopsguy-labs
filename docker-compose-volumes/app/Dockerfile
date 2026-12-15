FROM python:3.13-alpine
RUN pip install --no-cache-dir "psycopg[binary]==3.2.*"
COPY app.py /app.py
CMD ["python", "-u", "/app.py"]
