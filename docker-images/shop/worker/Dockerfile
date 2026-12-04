FROM localhost:5052/shop/base:1.0
COPY worker.sh /usr/local/bin/worker.sh
ENV QUEUE=orders
CMD ["worker.sh"]
