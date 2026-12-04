FROM localhost:5052/alpine:3.21 AS alpine
ARG BUILD_ID
RUN echo "$BUILD_ID" > /etc/lab-build-id

FROM scratch
COPY --from=alpine / /
ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
CMD ["/bin/sh"]
