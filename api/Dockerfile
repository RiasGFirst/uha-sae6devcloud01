FROM python:3.8-slim

RUN adduser --disabled-password --gecos "" appuser

WORKDIR /data
EXPOSE 8080

COPY requirements.txt .

# hadolint ignore=DL3013
RUN pip install --upgrade pip --no-cache-dir 

RUN pip install wheel==0.45.1 setuptools==75.3.3 --no-cache-dir && pip install -r requirements.txt -v --no-cache-dir --no-build-isolation

USER appuser

COPY ./addrservice/ ./addrservice
COPY ./configs/ ./configs
COPY ./schema/ ./schema

CMD ["python","-m" , "addrservice.tornado.server", "--port", "8080", "--config", "./configs/addressbook-local.yaml"]