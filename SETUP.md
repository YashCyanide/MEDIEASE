# MediEase - Local Setup Guide

Complete guide to set up and run MediEase telemedicine platform on your local machine.

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- **Node.js** (v18.x or higher) - [Download](https://nodejs.org/)
- **Python** (v3.8 or higher) - [Download](https://www.python.org/)
- **MongoDB** (v6.x or higher) - [Download](https://www.mongodb.com/try/download/community)
- **Git** - [Download](https://git-scm.com/)
- **Tesseract OCR** - Required for PDF text extraction
  - Windows: [Download](https://github.com/UB-Mannheim/tesseract/wiki)
  - Linux: `sudo apt-get install tesseract-ocr`
  - macOS: `brew install tesseract`

## 🚀 Quick Start (Automated Setup)

### Windows
```bash
# Run the automated setup script
./setup.sh
```

### Linux/macOS
```bash
# Make the script executable
chmod +x setup.sh

# Run the setup script
./setup.sh
```

The script will automatically:
- Check and verify all prerequisites
- Install dependencies for Backend, Frontend, and Flask
- Set up environment variables
- Start all services

## 📦 Manual Setup

### 1. Clone the Repository

```bash
git clone https://github.com/YashCyanide/MEDIEASE.git
cd MEDIEASE
```

### 2. Backend Setup (Node.js/Express)

```bash
cd Backend

# Install dependencies
npm install

# Create .env file
cat > .env << EOF
MONGO_URL=mongodb://localhost:27017/mediease
JWT_SECRET=your_jwt_secret_key_here
PORT=5000
CLIENT_URL=http://localhost:5173
RAZORPAY_KEY_ID=your_razorpay_key
RAZORPAY_KEY_SECRET=your_razorpay_secret
EOF

# Start MongoDB (if not running)
# Windows: Start MongoDB service from Services
# Linux/macOS: sudo systemctl start mongod

# Run the backend server
npm start
# Or for development with auto-reload
npm run start-dev
```

Backend will run on: `http://localhost:5000`

### 3. Flask Backend Setup (AI Service)

```bash
cd Flask

# Create virtual environment
python -m venv venv

# Activate virtual environment
# Windows:
venv\Scripts\activate
# Linux/macOS:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Create .env file
cat > .env << EOF
TWILIO_ACCOUNT_SID=your_twilio_account_sid
TWILIO_AUTH_TOKEN=your_twilio_auth_token
TWILIO_PHONE_NUMBER=your_twilio_phone_number
TARGET_PHONE_NUMBER=your_target_phone_number
GOOGLE_API_KEY=your_google_gemini_api_key
EOF

# Run Flask server
python app.py
```

Flask will run on: `http://localhost:5001`

### 4. Frontend Setup (React/Vite)

```bash
cd Frontend

# Install dependencies
npm install

# Create .env file
cat > .env << EOF
VITE_BACKEND_URL=http://localhost:5000
VITE_FLASK_URL=http://localhost:5001
VITE_CLOUDINARY_CLOUD_NAME=your_cloudinary_cloud_name
VITE_CLOUDINARY_UPLOAD_PRESET=your_cloudinary_preset
EOF

# Run development server
npm run dev
```

Frontend will run on: `http://localhost:5173`

## 🔑 Environment Variables

### Backend (.env)
```env
MONGO_URL=mongodb://localhost:27017/mediease
JWT_SECRET=your_jwt_secret_key_here
PORT=5000
CLIENT_URL=http://localhost:5173
RAZORPAY_KEY_ID=your_razorpay_key
RAZORPAY_KEY_SECRET=your_razorpay_secret
```

### Flask (.env)
```env
TWILIO_ACCOUNT_SID=your_twilio_account_sid
TWILIO_AUTH_TOKEN=your_twilio_auth_token
TWILIO_PHONE_NUMBER=your_twilio_phone_number
TARGET_PHONE_NUMBER=your_target_phone_number
GOOGLE_API_KEY=your_google_gemini_api_key
```

### Frontend (.env)
```env
VITE_BACKEND_URL=http://localhost:5000
VITE_FLASK_URL=http://localhost:5001
VITE_CLOUDINARY_CLOUD_NAME=your_cloudinary_cloud_name
VITE_CLOUDINARY_UPLOAD_PRESET=your_cloudinary_preset
```

## 🔧 External Services Setup

### 1. MongoDB
- Install MongoDB Community Edition
- Start MongoDB service
- Default connection: `mongodb://localhost:27017`

### 2. Twilio (SMS/WhatsApp)
- Sign up at [Twilio](https://www.twilio.com/)
- Get Account SID and Auth Token from Console
- Get a Twilio phone number

### 3. Google Gemini AI
- Get API key from [Google AI Studio](https://makersuite.google.com/app/apikey)
- Add to Flask .env file

### 4. Cloudinary (Image Upload)
- Sign up at [Cloudinary](https://cloudinary.com/)
- Get Cloud Name and Upload Preset
- Add to Frontend .env file

### 5. Razorpay (Payments)
- Sign up at [Razorpay](https://razorpay.com/)
- Get API Key and Secret from Dashboard
- Add to Backend .env file

## 🏃 Running the Application

### Start All Services

**Terminal 1 - Backend:**
```bash
cd Backend
npm start
```

**Terminal 2 - Flask:**
```bash
cd Flask
source venv/bin/activate  # or venv\Scripts\activate on Windows
python app.py
```

**Terminal 3 - Frontend:**
```bash
cd Frontend
npm run dev
```

### Access the Application
- Frontend: http://localhost:5173
- Backend API: http://localhost:5000
- Flask API: http://localhost:5001

## 🧪 Testing

### Backend
```bash
cd Backend
npm test
```

### Frontend
```bash
cd Frontend
npm run lint
```

## 📱 Default Admin Credentials

After first run, create an admin user through the application or MongoDB:

```javascript
// MongoDB Shell
use mediease
db.users.insertOne({
  name: "Admin",
  email: "admin@mediease.com",
  password: "$2a$10$hashed_password_here",
  role: "admin",
  isApproved: true
})
```

## 🐛 Troubleshooting

### MongoDB Connection Error
```bash
# Check if MongoDB is running
# Windows: Check Services
# Linux/macOS:
sudo systemctl status mongod
```

### Port Already in Use
```bash
# Find and kill process using port
# Windows:
netstat -ano | findstr :5000
taskkill /PID <PID> /F

# Linux/macOS:
lsof -ti:5000 | xargs kill -9
```

### Python Dependencies Error
```bash
# Upgrade pip
python -m pip install --upgrade pip

# Reinstall dependencies
pip install -r requirements.txt --force-reinstall
```

### Tesseract Not Found
- Ensure Tesseract is installed and added to PATH
- Windows: Add `C:\Program Files\Tesseract-OCR` to PATH
- Verify: `tesseract --version`

## 📚 Project Structure

```
MediEase/
├── Backend/          # Node.js Express API
├── Flask/            # Python Flask AI Service
├── Frontend/         # React Vite Application
├── setup.sh          # Automated setup script
├── README.md         # Project documentation
└── SETUP.md          # This file
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the ISC License.

## 💬 Support

For issues and questions:
- GitHub Issues: [Create an issue](https://github.com/YashCyanide/MEDIEASE/issues)
- Email: support@mediease.com

## 🎉 Success!

If all services are running without errors, you should see:
- ✅ Backend running on port 5000
- ✅ Flask running on port 5001
- ✅ Frontend running on port 5173
- ✅ MongoDB connected successfully

Visit http://localhost:5173 to start using MediEase!
