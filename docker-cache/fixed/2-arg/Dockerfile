FROM python:3.13-slim
WORKDIR /orders-api
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
ENV APP_VERSION=1.0
ARG BUILD_TIME
LABEL build-time=$BUILD_TIME
EXPOSE 8000
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "app:app"]
