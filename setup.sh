#!/bin/bash

# MediEase Automated Setup Script
# This script automates the setup process for the MediEase application

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }
print_info() { echo -e "${BLUE}ℹ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }

# Print banner
echo -e "${BLUE}"
echo "╔═══════════════════════════════════════════════════════╗"
echo "║           MediEase Setup Script v1.0                  ║"
echo "║     Automated Installation & Configuration            ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Version comparison
version_ge() {
    printf '%s\n%s\n' "$2" "$1" | sort -V -C
}

# Check Node.js
check_node() {
    print_info "Checking Node.js installation..."
    if command_exists node; then
        NODE_VERSION=$(node -v | cut -d'v' -f2)
        if version_ge "$NODE_VERSION" "18.0.0"; then
            print_success "Node.js $NODE_VERSION installed"
            return 0
        else
            print_warning "Node.js $NODE_VERSION found, but v18+ required"
            return 1
        fi
    else
        print_error "Node.js not found"
        return 1
    fi
}

# Check Python
check_python() {
    print_info "Checking Python installation..."
    if command_exists python3; then
        PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
        if version_ge "$PYTHON_VERSION" "3.8.0"; then
            print_success "Python $PYTHON_VERSION installed"
            return 0
        else
            print_warning "Python $PYTHON_VERSION found, but v3.8+ required"
            return 1
        fi
    elif command_exists python; then
        PYTHON_VERSION=$(python --version | cut -d' ' -f2)
        if version_ge "$PYTHON_VERSION" "3.8.0"; then
            print_success "Python $PYTHON_VERSION installed"
            return 0
        fi
    fi
    print_error "Python 3.8+ not found"
    return 1
}

# Check MongoDB
check_mongodb() {
    print_info "Checking MongoDB installation..."
    if command_exists mongod; then
        MONGO_VERSION=$(mongod --version | grep "db version" | cut -d'v' -f2 | cut -d'.' -f1)
        print_success "MongoDB installed"
        return 0
    else
        print_warning "MongoDB not found - please install manually"
        return 1
    fi
}

# Check Git
check_git() {
    print_info "Checking Git installation..."
    if command_exists git; then
        GIT_VERSION=$(git --version | cut -d' ' -f3)
        print_success "Git $GIT_VERSION installed"
        return 0
    else
        print_error "Git not found"
        return 1
    fi
}

# Check Tesseract
check_tesseract() {
    print_info "Checking Tesseract OCR installation..."
    if command_exists tesseract; then
        TESSERACT_VERSION=$(tesseract --version 2>&1 | head -n1 | cut -d' ' -f2)
        print_success "Tesseract $TESSERACT_VERSION installed"
        return 0
    else
        print_warning "Tesseract OCR not found - required for PDF processing"
        return 1
    fi
}

# Main prerequisite check
check_prerequisites() {
    echo ""
    print_info "Checking prerequisites..."
    echo ""
    
    MISSING_DEPS=0
    
    check_node || MISSING_DEPS=$((MISSING_DEPS + 1))
    check_python || MISSING_DEPS=$((MISSING_DEPS + 1))
    check_git || MISSING_DEPS=$((MISSING_DEPS + 1))
    check_mongodb || MISSING_DEPS=$((MISSING_DEPS + 1))
    check_tesseract || MISSING_DEPS=$((MISSING_DEPS + 1))
    
    echo ""
    if [ $MISSING_DEPS -gt 0 ]; then
        print_warning "$MISSING_DEPS prerequisite(s) missing or outdated"
        print_info "Please install missing dependencies before continuing"
        read -p "Continue anyway? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    else
        print_success "All prerequisites satisfied!"
    fi
}

# Setup Backend
setup_backend() {
    echo ""
    print_info "Setting up Backend (Node.js/Express)..."
    
    cd Backend
    
    if [ ! -f "package.json" ]; then
        print_error "Backend package.json not found"
        cd ..
        return 1
    fi
    
    print_info "Installing Backend dependencies..."
    npm install
    
    if [ ! -f ".env" ]; then
        print_info "Creating Backend .env file..."
        cat > .env << EOF
MONGO_URL=mongodb://localhost:27017/mediease
JWT_SECRET=$(openssl rand -hex 32 2>/dev/null || echo "your_jwt_secret_key_here")
PORT=5000
CLIENT_URL=http://localhost:5173
RAZORPAY_KEY_ID=your_razorpay_key
RAZORPAY_KEY_SECRET=your_razorpay_secret
EOF
        print_warning "Please update Backend/.env with your API keys"
    else
        print_info "Backend .env already exists"
    fi
    
    cd ..
    print_success "Backend setup complete"
}

# Setup Flask
setup_flask() {
    echo ""
    print_info "Setting up Flask (AI Service)..."
    
    cd Flask
    
    if [ ! -f "requirements.txt" ]; then
        print_error "Flask requirements.txt not found"
        cd ..
        return 1
    fi
    
    # Determine Python command
    PYTHON_CMD="python3"
    if ! command_exists python3; then
        PYTHON_CMD="python"
    fi
    
    print_info "Creating Python virtual environment..."
    $PYTHON_CMD -m venv venv
    
    print_info "Activating virtual environment..."
    if [ -f "venv/bin/activate" ]; then
        source venv/bin/activate
    elif [ -f "venv/Scripts/activate" ]; then
        source venv/Scripts/activate
    fi
    
    print_info "Installing Flask dependencies..."
    pip install --upgrade pip
    pip install -r requirements.txt
    
    if [ ! -f ".env" ]; then
        print_info "Creating Flask .env file..."
        cat > .env << EOF
TWILIO_ACCOUNT_SID=your_twilio_account_sid
TWILIO_AUTH_TOKEN=your_twilio_auth_token
TWILIO_PHONE_NUMBER=your_twilio_phone_number
TARGET_PHONE_NUMBER=your_target_phone_number
GOOGLE_API_KEY=your_google_gemini_api_key
EOF
        print_warning "Please update Flask/.env with your API keys"
    else
        print_info "Flask .env already exists"
    fi
    
    deactivate 2>/dev/null || true
    cd ..
    print_success "Flask setup complete"
}

# Setup Frontend
setup_frontend() {
    echo ""
    print_info "Setting up Frontend (React/Vite)..."
    
    cd Frontend
    
    if [ ! -f "package.json" ]; then
        print_error "Frontend package.json not found"
        cd ..
        return 1
    fi
    
    print_info "Installing Frontend dependencies..."
    npm install
    
    if [ ! -f ".env" ]; then
        print_info "Creating Frontend .env file..."
        cat > .env << EOF
VITE_BACKEND_URL=http://localhost:5000
VITE_FLASK_URL=http://localhost:5001
VITE_CLOUDINARY_CLOUD_NAME=your_cloudinary_cloud_name
VITE_CLOUDINARY_UPLOAD_PRESET=your_cloudinary_preset
EOF
        print_warning "Please update Frontend/.env with your API keys"
    else
        print_info "Frontend .env already exists"
    fi
    
    cd ..
    print_success "Frontend setup complete"
}

# Start services
start_services() {
    echo ""
    print_info "Starting services..."
    
    # Check if MongoDB is running
    if command_exists mongod; then
        if ! pgrep -x "mongod" > /dev/null; then
            print_info "Starting MongoDB..."
            if [[ "$OSTYPE" == "darwin"* ]]; then
                brew services start mongodb-community 2>/dev/null || mongod --fork --logpath /tmp/mongodb.log
            elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
                sudo systemctl start mongod 2>/dev/null || mongod --fork --logpath /tmp/mongodb.log
            else
                print_warning "Please start MongoDB manually"
            fi
        else
            print_success "MongoDB already running"
        fi
    fi
    
    echo ""
    print_success "Setup complete!"
    echo ""
    print_info "To start the application, run these commands in separate terminals:"
    echo ""
    echo -e "${YELLOW}Terminal 1 - Backend:${NC}"
    echo "  cd Backend && npm start"
    echo ""
    echo -e "${YELLOW}Terminal 2 - Flask:${NC}"
    echo "  cd Flask && source venv/bin/activate && python app.py"
    echo ""
    echo -e "${YELLOW}Terminal 3 - Frontend:${NC}"
    echo "  cd Frontend && npm run dev"
    echo ""
    print_info "Access the application at: http://localhost:5173"
    echo ""
}

# Main execution
main() {
    check_prerequisites
    setup_backend
    setup_flask
    setup_frontend
    start_services
}

# Run main function
main
