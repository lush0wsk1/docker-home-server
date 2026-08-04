FROM python:3.12-alpine

RUN apk add --no-cache dcron
RUN pip install --no-cache-dir telethon==1.37.0

COPY uploader.py /uploader.py
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV UPLOAD_DIR=/upload
ENV UPLOADED_DIR=/upload/uploaded
ENV SESSION_DIR=/data
ENV CRON_SCHEDULE="0 */6 * * *"

ENTRYPOINT ["/entrypoint.sh"]
