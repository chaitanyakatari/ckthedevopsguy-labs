FROM alpine:3.22
COPY db_password.txt /tmp/db_password.txt
RUN test -s /tmp/db_password.txt && echo configured > /status \
    && rm /tmp/db_password.txt
CMD ["cat", "/status"]
