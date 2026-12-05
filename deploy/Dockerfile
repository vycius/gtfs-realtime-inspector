FROM python:3.12-alpine
WORKDIR /srv
COPY server.py /srv/server.py
COPY web /srv/web
WORKDIR /srv/web
EXPOSE 8080
CMD ["python", "/srv/server.py"]
