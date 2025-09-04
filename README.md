❓ Asked Questions & Solutions
1. Driver Conflict

Problem: Multiple drivers claim the same slot.

Solution:

Use phone GPS or GPS-enabled camera to verify.

If a conflict arises:

Fine collected directly from the parked driver’s wallet.

Reroute the incoming driver to the next available slot.

3. Buffer Time Wastage

Problem: 20 min buffer time between slots might go unused if the next slot isn’t booked.

Solution:

If the next slot isn’t booked before 30 minutes, the 20 min buffer is reassigned for bike parking.

🌟 Unique Features

🤖 Agentic Booking Chatbot – Conversational booking experience.

💰 Dynamic Pricing & Personalized Slot Recommendation – Smarter allocation and better efficiency.

🏦 Wallet Payment Method – Especially for agents and fine deductions.

🔮 Future Ideas

🗺 Agentic Slot Booking using Google Maps Integration.

📲 Smart Notification System – Reminders, conflict alerts, and personalized offers.

👥 Team Members & Roles

Vishwa P – Full-Stack Developer & GenAI

Sanjivkumar J – Full-Stack Developer

Rayyan – Full-Stack Developer

Arun Srinivas A – Machine Learning

Rohan Kumar K V – Machine Learning & Chatbot


# 🚗 Smart Parking System - Hackathon Project

A comprehensive smart parking solution built with Flutter and Machine Learning for the hackathon.

## 🎯 Project Overview

This project is a smart parking system that helps drivers find available parking spots using AI-powered predictions and real-time data. It includes both a mobile app (Flutter) and a machine learning backend for intelligent parking recommendations.

## ✨ Features

### 🚙 Driver Features
- **Real-time Parking Spot Discovery**: Find available parking spots near your destination
- **AI-Powered Predictions**: ML algorithms predict parking availability
- **AR Navigation**: Augmented reality view for easy parking spot location
- **Booking Management**: Reserve parking spots in advance
- **Wallet Integration**: Seamless payment processing
- **Recent Bookings**: Track your parking history

### 🏢 Owner Features
- **Space Management**: Add and manage parking spaces
- **Analytics Dashboard**: Monitor parking space utilization and revenue
- **Booking Overview**: View all bookings for your spaces
- **Real-time Updates**: Live updates on space availability

### 🤖 AI/ML Features
- **Parking Availability Prediction**: Machine learning models predict parking spot availability
- **Smart Recommendations**: AI suggests optimal parking locations
- **Data Analytics**: Insights from parking patterns and usage data

## 🛠️ Technology Stack

### Frontend
- **Flutter**: Cross-platform mobile app development
- **Dart**: Programming language
- **Material Design**: Modern UI/UX components

### Backend & Services
- **Supabase**: Backend-as-a-Service (Database, Authentication, Real-time)
- **Python**: ML backend services
- **Flask**: API framework for ML services
- **PostgreSQL**: Database (via Supabase)

### Machine Learning
- **Scikit-learn**: ML algorithms for parking prediction
- **Pandas**: Data manipulation and analysis
- **NumPy**: Numerical computing
- **Pickle**: Model serialization

### Platforms
- **Android**: Native Android support
- **iOS**: Native iOS support
- **macOS**: Desktop support
- **Web**: Progressive web app

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (latest stable version)
- Python 3.8+
- Git
- Android Studio / Xcode (for mobile development)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/CloudCouchOrg/hackathon-hackathon-ccid-6.git
   cd hackathon-hackathon-ccid-6
   ```

2. **Setup Flutter App**
   ```bash
   cd Flutter_app
   flutter pub get
   flutter doctor
   ```

3. **Setup ML Backend**
   ```bash
   cd ../ML
   pip install -r requirements.txt
   ```

4. **Configure Supabase**
   - Create a Supabase project
   - Update `Flutter_app/lib/config/supabase_client.dart` with your credentials
   - Run the SQL schema: `Flutter_app/supabase_schema.sql`

5. **Run the Application**
   ```bash
   cd Flutter_app
   flutter run
   ```

## 📱 App Structure

```
Flutter_app/
├── lib/
│   ├── config/          # App configuration and services
│   ├── controllers/     # Business logic controllers
│   ├── models/          # Data models
│   ├── services/        # API and external services
│   ├── views/           # UI screens
│   │   ├── auth/        # Authentication screens
│   │   ├── driver/      # Driver-specific screens
│   │   └── owner/       # Owner-specific screens
│   └── widgets/         # Reusable UI components
├── assets/              # Images, fonts, and icons
├── android/             # Android-specific configuration
├── ios/                 # iOS-specific configuration
└── macos/               # macOS-specific configuration
```

## 🤖 ML Backend Structure

```
ML/
├── backend.py           # Flask API server
├── train.py            # Model training script
├── parking_model.pkl   # Trained ML model
├── parking_scaler.pkl  # Data scaler
└── dummy_parking_puducherry.csv  # Sample dataset
```

## 🔧 Configuration

### Environment Variables
Create a `.env` file in the Flutter_app directory:
```env
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key
ML_SERVICE_URL=http://localhost:5000
```

### ML Service Configuration
Update `ML/backend.py` with your model paths and API endpoints.

## 📊 Database Schema

The project uses Supabase with the following main tables:
- `users`: User profiles and authentication
- `parking_spaces`: Available parking locations
- `parking_slots`: Individual parking spots
- `bookings`: Parking reservations
- `wallets`: User payment information

## 🧪 Testing

### Flutter Tests
```bash
cd Flutter_app
flutter test
```

### ML Service Tests
```bash
cd ML
python test_flask_api.py
```

## 📈 API Endpoints

### ML Service Endpoints
- `POST /predict`: Get parking availability predictions
- `GET /health`: Service health check
- `POST /train`: Retrain the ML model

### Supabase Endpoints
- Authentication (signup, login, logout)
- Real-time database operations
- File storage for parking space images

## 🚀 Deployment

### Flutter App
- **Android**: Build APK with `flutter build apk`
- **iOS**: Build with Xcode
- **Web**: Deploy to Firebase Hosting or similar

### ML Service
- Deploy to cloud platforms (Heroku, AWS, Google Cloud)
- Use Docker for containerization
- Set up CI/CD pipelines

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📝 License

This project is created for hackathon purposes.

## 👥 Team

Built with ❤️ for the hackathon by the development team.

## 🎉 Acknowledgments

- Flutter team for the amazing framework
- Supabase for the backend services
- Open source ML libraries
- Hackathon organizers and mentors

---

**Happy Coding! 🚀**
