# Temel imaj
FROM python:3.10-slim

# Ortam ayarları
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Çalışma dizini
WORKDIR /app

# Sistem bağımlılıkları
RUN apt-get update && apt-get install -y build-essential curl && rm -rf /var/lib/apt/lists/*

# Gereken dosyaları kopyala
COPY requirements.txt .

# Python bağımlılıklarını yükle
RUN pip install --upgrade pip && pip install -r requirements.txt

# Proje dosyalarının tamamını kopyala
COPY . .

# API sunucusunu başlat
CMD ["uvicorn", "api.main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
