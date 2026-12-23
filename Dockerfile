FROM python:3.11-slim
WORKDIR /app
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1
COPY requirements-serve.txt .
RUN pip install --no-cache-dir -r requirements-serve.txt
RUN pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu
COPY app/ ./app/
COPY src/ ./src/
RUN python -c 'import urllib.request, zipfile, os; url="https://github.com/nivrithakunduru-web/TICKET_ROUTER/releases/download/model-v1.0.0/ticketrouter-model-v1.zip"; os.makedirs("models", exist_ok=True); open("/tmp/model.zip", "wb").write(urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})).read()); zipfile.ZipFile("/tmp/model.zip").extractall("models"); os.remove("/tmp/model.zip"); assert all(os.path.isfile("models/"+f) for f in ["config.json", "model.pt", "featurizer.json"])'
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
