FROM alpine:3.22
RUN --mount=type=secret,id=db_password,env=DB_PASSWORD \
    test -n "$DB_PASSWORD" && echo configured > /status
CMD ["cat", "/status"]
