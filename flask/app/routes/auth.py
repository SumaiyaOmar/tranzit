from app.database import db
from flask import Blueprint, request, jsonify
from app.services.auth_service import AuthService
from app.utils.jwt_handler import JWTHandler
import logging

auth_bp = Blueprint('auth', __name__, url_prefix='/api/auth')
logger = logging.getLogger(__name__)

# ============================================================
# ENDPOINT 1: REGISTER
# ============================================================

@auth_bp.route('/register', methods=['POST'])
def register():
    """
    Register new user
    Expected JSON: {
        "name": "John Doe",
        "national_id": "1234567890",
        "email": "john@example.com",
        "password": "password123"
    }
    """
    try:
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'message': 'No data provided'
            }), 400
        
        name = data.get('name', '').strip()
        national_id = data.get('national_id', '').strip()
        email = data.get('email', '').strip().lower()
        password = data.get('password', '')
        
        # Call service
        result = AuthService.register(name, national_id, email, password)
        
        if result['success']:
            return jsonify(result), 201
        else:
            return jsonify(result), 400
    
    except Exception as e:
        logger.error(f"Register error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error during registration: {str(e)}'
        }), 500


# ============================================================
# ENDPOINT 2: LOGIN
# ============================================================

@auth_bp.route('/login', methods=['POST'])
def login():
    """
    Login user
    Expected JSON: {
        "email": "john@example.com",
        "password": "password123"
    }
    """
    try:
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'message': 'No data provided'
            }), 400
        
        email = data.get('email', '').strip().lower()
        password = data.get('password', '')
        
        # Call service
        result = AuthService.login(email, password)
        
        if result['success']:
            return jsonify(result), 200
        else:
            return jsonify(result), 401
    
    except Exception as e:
        logger.error(f"Login error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error during login: {str(e)}'
        }), 500


# ============================================================
# ENDPOINT 3: VERIFY TOKEN
# ============================================================

@auth_bp.route('/verify-token', methods=['GET'])
def verify_token():
    """
    Verify if token is valid
    Expected header: Authorization: Bearer <token>
    """
    try:
        # Extract token
        token = JWTHandler.extract_token_from_header(request)
        
        # Call service
        result = AuthService.verify_token(token)
        
        if result['success']:
            return jsonify(result), 200
        else:
            return jsonify(result), 401
    
    except Exception as e:
        logger.error(f"Token verification error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error verifying token: {str(e)}'
        }), 500

