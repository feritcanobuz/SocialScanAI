# SocialScanAI

## Hibrit AI ile Akıllı Ürün Arama ve Gerçek Zamanlı Takip Sistemi

SocialScanAI, modern e-ticaret deneyimini daha sezgisel, verimli ve akıllı hale getirmeyi amaçlayan bir araştırma ve geliştirme projesidir. Sistem, kullanıcıların karar verme süreçlerindeki sürtünmeyi ortadan kaldırmak ve satıcıların pazar taleplerine daha dinamik yanıt vermelerini sağlamak için teknoloji ve veriyi birleştiren bir "akıllı katman" oluşturur.

Proje, günümüz dijital pazar yerlerinin en büyük sorunları olan belirsiz arama niyeti, karar yorgunluğu ve gizli talep sinyalleri gibi problemlere odaklanarak üç katmanlı, bütünleşik bir çözüm sunar. Kontrollü bir veri seti üzerinde geliştirilen bu prototip, çoklu yapay zeka modellerinin ve gelişmiş sıralama füzyon tekniklerinin bir araya getirilmesiyle uçtan uca çalışan bir sistemin fizibilitesini başarıyla kanıtlamıştır.

## Sistem Mimarisi ve Çekirdek Bileşenler

### Sezgisel Arama Motoru

Sistemin arama motoru, tek bir "her şeyi bilen" vektöre dayanmak yerine, her biri kendi alanında uzmanlaşmış çoklu vektör uzaylarında paralel bir arama stratejisi izler. Her ürün, farklı yapay zeka modelleri tarafından oluşturulan dört temel vektör ile temsil edilir:

**Görsel Kimlik (clip_vector)**: Ürün görselinin CLIP modelinin görüntü kodlayıcısından elde edilen temsili
**Görsel-Metinsel Bağlam (text_clip_vector)**: Ürün etiketleri ve açıklamalarının CLIP metin kodlayıcısından geçirilmesi
**Anlamsal Metin Vektörü (text_vector_st)**: Sentence Transformers modeli ile oluşturulan semantik temsil
**Hibrit Arama Uzayı (combined_vector)**: Görsel ve metinsel dünyalar arası köprü vektörü

Kullanıcı sorgusu geldiğinde, sistem dört farklı uzayda eş zamanlı arama gerçekleştirir ve sonuçları Reciprocal Rank Fusion (RRF) algoritması ile birleştirir.

## PriceLens Akıllı Karar Motoru

PriceLens, bir ürünün farklı mağazalardaki tekliflerini değerlendirirken basit fiyat karşılaştırmasının ötesine geçer. Sistem, Google Gemini API kullanarak Türkçe yorumların duygu analizini yapar ve aşağıdaki formül ile pricelens_score hesaplar:


### Tanımlar

- **S → avg_sentiment**

$$
S = \frac{1}{N} \sum_{i=1}^{N} \frac{polarity_i + intensity_i + density_i}{3}
$$

(N = geçerli yorum sayısı)

- **R → normalized_rating**

$$
R = \frac{\text{rating}}{5}
$$

- **V → value\_score\_norm**

$$
V_{\text{raw}} = \frac{\text{rating} \times 1000}{\text{price}}
$$

$$
V = \frac{V_{\text{raw}} - \min(V_{\text{raw}})}{\max(V_{\text{raw}}) - \min(V_{\text{raw}})}
$$

(0–1 aralığına normalize edilmiş value skoru)

- **C → confidence katsayısı**

$$
C = \max\left(0.2, \frac{\text{yorum sayısı}}{\text{max yorum sayısı}}\right)
$$

---

###  Formüller

#### Sentiment VARSA

$$
\text{PriceLens} = (0.40 \times S + 0.30 \times R + 0.30 \times V) \times C
$$

#### Sentiment YOKSA

$$
\text{PriceLens} = (0.50 \times R + 0.50 \times V) \times C
$$



PriceLens formülü, kullanıcı yorumlarından elde edilen duygu analizi skorunu, ürün puanını ve fiyat/performans değerini dengeli bir şekilde birleştirir.  
Böylece kullanıcıya yalnızca benzer ürünler değil, aynı zamanda en iyi fiyat–kalite oranına sahip seçenekler de sunulur.  
Sentiment verisi mevcutsa daha etkili, mevcut değilse puan ve değer metriği üzerinden dengeli bir hesaplama yapılır.



### Proaktif Zeka Katmanı

**B2C Bildirimleri**: Kullanıcılar ürünleri takip ettiğinde, sistem fiyat düşüşü ve stok yenilenmesi durumlarında WhatsApp üzerinden kişiselleştirilmiş bildirimler gönderir.

**B2B İçgörüleri**: Aynı ürünü takip eden kullanıcı sayısı belirli eşiği aştığında, satıcılara talep sinyali olarak uyarı gönderilir.

## Teknolojiler ve Araçlar

**Programlama Dili**: Python

**Web Framework**: FastAPI

**AI/ML Modelleri**: OpenAI CLIP ViT-B-32, Sentence-Transformers (all-MiniLM-L6-v2)

**Dil Modeli**: Google Gemini API

**Bildirim Servisi**: Twilio WhatsApp API

**Veri Depolama**: JSON dosyaları

**Container Teknolojisi**: Docker

**Frontend**: Vanilla HTML/CSS/JavaScript

## Proje Yapısı

```
SocialScanAI-Hackathon/
├── api/
│   ├── main.py                         # FastAPI ana uygulama
│   └── notification_worker.py          # WhatsApp bildirim servisi
├── config/
│   ├── config_loader.py                # Sistem yapılandırma yöneticisi
│   └── config.yaml                     # Ana konfigürasyon dosyası
├── dukkans/                            # E-ticaret mağaza simülasyonu
│   ├── ecommerce1/
│   │   └── backend/
│   │       ├── data/
│   │       │   ├── product/           # JSON ürün veritabanı
│   │       │   │   ├── ayakkabi.json
│   │       │   │   ├── sapka.json
│   │       │   │   ├── sweat.json
│   │       │   │   └── tshirt.json
│   │       │   ├── comments/       # Müşteri yorumları
│   │       │   └── images/         # Ürün görselleri
│   │       │       ├── ayakkabi/
│   │       │       ├── sapka/
│   │       │       ├── sweat/
│   │       │       └── tshirt/
│   │       └── main.py
│   ├── ecommerce2/                 # Aynı yapı
│   └── ecommerce3/                 # Aynı yapı
│                    
├── frontend/
│   └── index.html                  # Web kullanıcı arayüzü
├── tools/
│   └── data_tool/
│       ├── ops/                    # Veri işleme pipeline'ları
│       │   ├── embed_clip.py           # Görsellerden CLIP vektörü üretir, eksik ürünlere clip_vector ekler (GPU destekli)
│       │   ├── embed_combined.py       # Görsel (CLIP) ve metin (Text-CLIP) vektörlerini birleştirip combined_vector üretir (normalize & ağırlıklı)
│       │   ├── embed_text_clip.py      # Açıklama + etiketlerden CLIP metin vektörü üretir, eksik ürünlere text_vector_clip ekler.
│       │   ├── embed_text_st.py        # Açıklama + etiketlerden Sentence-Transformers metin vektörü üretir, eksik ürünlere ekler
│       │   ├── gen_gemini.py           # Gemini API ile ürün açıklaması ve görsel etiketler oluşturur, eksik alanları tamamlar
│       │   └── sentiment_pipeline.py   # Gemini API ile yorumlara duygu analizi uygular, cache ve yorum dosyalarını günceller. └
│       │   └── calc_metrics.py         # PriceLens skor hesaplama ve ürün verilerini güncelleme scripti
│       │   └── product_add.py          # Yeni ürün ekleme, görsel kopyalama ve veri dosyalarını güncelleme scripti
│       │   └── rating_updater.py       # Yorumlardan ortalama ve istatistiksel rating değerlerini hesaplayıp ürün dosyalarına işler.
│       │   └── run_all_pipeline.py     # Dosya değişikliklerini izleyip gerekli veri işleme scriptlerini otomatik tetikler.
│       │   └── run_all_stores.py       # Tüm store backend ve frontend’lerini tek komutla başlatır, linkleri otomatik açar
│       │
│       │── search/                 # Hibrit arama algoritmaları
│       │   ├── search_by_image.py      # CLIP ve Combined vektörleri RRF ile birleştirip Pricelens skoruna göre ürünleri karşılaştıran görsel arama sistemi.
│       │   └── search_by_text.py       # Metin tabanlı hibrit arama yapıp Pricelens skoruna göre en iyi ürünü bulur.
│       │   
│       ├── hashutil.py                 # Ürün ve yorum verilerinden SHA-256 hash üretir; değişiklik tespitinde kullanılır
│       ├── main.py                     # Dukkans veri yönetim CLI’si; config özetini gösterir ve product-add komutunu çağırır
│       ├── text_utils.py               # Metin normalizasyonu, hash üretimi, JSON okuma/yazma ve cache yönetimi yardımcı fonksiyonları
│       ├── util_id.py                  # Mevcut ID listesini inceleyip kategori ön ekine göre bir sonraki sıra numarasını üreten yardımcı fonksiyon
│       
│        
├── .env                           # Environment variables
├── .gitignore
├── docker-compose.yml             # Docker servis tanımları
├── Dockerfile                     # Container build instructions
├── README.md
└── requirements.txt               # Python dependencies
```

## Kurulum ve Çalıştırma

### Ön Gereksinimler

Docker Desktop'ın yüklü ve çalışır durumda olması gerekmektedir. Ayrıca sistem minimum 4GB RAM ve port 8000 ile 8080'in boş olmasını gerektirir.

### Adım 1: Projeyi Klonlama

```bash
git clone <repository-url>
cd SocialScanAI-Hackathon
```

### Adım 2: Environment Dosyası Hazırlama

```bash
cp .env_example .env
```

`.env` dosyasını düzenleyerek gerekli API anahtarlarını ekleyin:

```env
GEMINI_API_KEY=your_gemini_api_key_here
TWILIO_ACCOUNT_SID=your_twilio_sid
TWILIO_AUTH_TOKEN=your_twilio_token
TWILIO_PHONE_NUMBER=your_twilio_phone
```

### Adım 3: Docker Container'larını Başlatma

```bash
docker-compose up --build -d
```

Bu komut üç servisi başlatır:
- **backend**: FastAPI uygulaması (Port 8000)
- **frontend**: HTTP server (Port 8080)  
- **worker**: WhatsApp bildirim servisi

### Adım 4: AI Modellerinin Yüklenmesini Bekleme

İlk başlatmada AI modelleri indirilir ve yüklenir. Bu işlem 2-5 dakika sürebilir:

```bash
docker-compose logs -f backend
```

"Application startup complete." mesajını bekleyin.

### Adım 5: Uygulamayı Kullanma

**Frontend**: http://localhost:8080
**API Dokümantasyonu**: http://localhost:8000/docs
**Health Check**: http://localhost:8000/health

## API Endpoint'leri

### Metin Tabanlı Arama

```http
POST /api/search/text
Content-Type: application/json

{
  "query": "nike air force beyaz",
  "category": "ayakkabi",
  "top_n": 5
}
```

### Görsel Tabanlı Arama

```http
POST /api/search/image
Content-Type: multipart/form-data

category: ayakkabi
image: [binary file]
top_n: 5
```

### Ürün Takibi

```http
POST /api/track
Content-Type: application/json

{
  "user_identifier": "5321234567",
  "product_id": "ayk_03", 
  "track_type": "price",
  "value": "4200",
  "shop": "ecommerce1",
  "category": "ayakkabi"
}
```

## Geliştirme ve Debug

### Log İzleme

```bash
# Tüm servislerin logları
docker-compose logs -f

# Sadece backend logları  
docker-compose logs -f backend

# Sadece worker logları
docker-compose logs -f worker
```

### Servis Yeniden Başlatma

```bash
# Tüm servisleri yeniden başlat
docker-compose restart

# Sadece backend'i yeniden başlat
docker-compose restart backend
```

### Container'ları Durdurma

```bash
docker-compose down
```

### Sistem Temizliği

```bash
docker-compose down
docker system prune -f
docker-compose up --build -d
```

## Sorun Giderme

### "Failed to fetch" Hatası

Bu hata genellikle backend'in tam olarak başlamamasından kaynaklanır. AI modellerinin yüklenmesini bekleyin ve health check endpoint'ini kontrol edin.

### Model Yükleme Sorunları

İnternet bağlantısı ve disk alanı (minimum 4GB) kontrolü yapın. Container loglarını inceleyin.

### Port Çakışması

8000 veya 8080 portları kullanımdaysa farklı portlar kullanabilir veya çakışan uygulamaları kapatabilirsiniz.

## Performans Metrikleri

**Arama Hızı**: ~100ms (model yüklendikten sonra)
**Model Yükleme Süresi**: 2-5 dakika (ilk başlatma)
**Bellek Kullanımı**: ~3GB (tüm AI modelleri dahil)
**Desteklenen Dosya Formatları**: JPG, PNG, JPEG

## Lisans

Bu proje MIT lisansı altında lisanslanmıştır.











