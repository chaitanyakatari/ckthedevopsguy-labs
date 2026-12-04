FROM alpine:3.22
RUN adduser -D -u 1000 app && mkdir /data && chown app:app /data
USER app
CMD ["sh", "-c", "date > /data/upload.txt && echo saved"]
