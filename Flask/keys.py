import os
from dotenv import load_dotenv

load_dotenv()

account_sid = os.getenv('TWILIO_ACCOUNT_SID')
auth_token = os.getenv('TWILIO_AUTH_TOKEN')

twilio_number = os.getenv('TWILIO_PHONE_NUMBER')
target_number = os.getenv('TARGET_PHONE_NUMBER')