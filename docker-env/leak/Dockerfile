FROM alpine:3.22
ARG DB_PASSWORD
ENV DB_PASSWORD=$DB_PASSWORD
RUN test -n "$DB_PASSWORD" && echo configured > /status
CMD ["cat", "/status"]
