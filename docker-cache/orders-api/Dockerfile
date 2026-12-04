FROM python:3.13-slim
WORKDIR /orders-api
COPY . .
RUN pip install --no-cache-dir -r requirements.txt
ENV APP_VERSION=1.0
EXPOSE 8000
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "app:app"]
