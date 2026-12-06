FROM alpine:3.22
RUN --mount=type=secret,id=db_password \
    test -s /run/secrets/db_password && echo configured > /status
CMD ["cat", "/status"]
