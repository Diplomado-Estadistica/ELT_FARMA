FROM python:3.14.0-slim
RUN apt-get update && apt-get install -y --no-install-recommends gcc libpq-dev postgresql-client
RUN pip install --no-cache-dir psycopg2-binary pandas sqlalchemy python-dotenv
WORKDIR /app
COPY . /app/
CMD ["python", "elt_pipeline.py"]