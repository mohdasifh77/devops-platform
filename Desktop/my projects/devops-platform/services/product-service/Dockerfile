FROM python:3.11-slim
WORKDIR /app
RUN useradd -u 1001 -m appuser
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY --chown=appuser . .
USER appuser
ENV PYTHONUNBUFFERED=1
EXPOSE 8002
HEALTHCHECK --interval=30s --timeout=5s CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8002/health')"
CMD ["uvicorn", "src.main:app", "--host", "0.0.0.0", "--port", "8002"]
