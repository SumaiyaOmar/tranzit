from flask import Blueprint, jsonify, request
from app.models.user import User
from app.models.user_profile import UserProfile
from app.services.account_service import AccountService
from app.utils.jwt_handler import JWTHandler
import logging

user_bp = Blueprint('user', __name__, url_prefix='/api/users')
logger = logging.getLogger(__name__)

# ============================================================
# ENDPOINT 1 & 2: GET AND UPDATE USER PROFILE
# ============================================================

@user_bp.route('/profile', methods=['GET', 'PUT'])
def user_profile():
    """
    GET: Get logged-in user's profile information
    PUT: Update user profile information (phone, bio only)
    
    """
    try:
        # Verify token and get user_id (for both GET and PUT)
        token = JWTHandler.extract_token_from_header(request)
        if not token:
            return jsonify({
                'success': False,
                'message': 'No token provided'
            }), 401
        
        user_id = JWTHandler.verify_token(token)
        if user_id is None:
            return jsonify({
                'success': False,
                'message': 'Invalid or expired token'
            }), 401
        
        # GET REQUEST
        if request.method == 'GET':
            # Get user basic info
            user = User.get_user_by_id(user_id)
            
            if not user:
                return jsonify({
                    'success': False,
                    'message': 'User not found'
                }), 404
            
            # Get user profile (medical history, etc.)
            profile = UserProfile.get_profile_by_user(user_id)
            
            return jsonify({
                'success': True,
                'message': 'Profile retrieved successfully',
                'data': {
                    'user_id': user['id'],
                    'name': user['name'],
                    'email': user['email'],
                    'national_id': user['national_id'],
                    'profile': profile if profile else None
                }
            }), 200
        
        # PUT REQUEST
        elif request.method == 'PUT':
            data = request.get_json()
            
            if not data:
                return jsonify({
                    'success': False,
                    'message': 'No data provided'
                }), 400
            
            phone_number = data.get('phone_number', '').strip()
            bio = data.get('bio', '').strip()
            
            # Validation
            if phone_number and len(phone_number) < 7:
                return jsonify({
                    'success': False,
                    'message': 'Phone number must be at least 7 characters'
                }), 400
            
            # Update profile
            success, message = UserProfile.update_profile(
                user_id,
                phone_number=phone_number if phone_number else None,
                bio=bio if bio else None
            )
            
            if not success:
                return jsonify({
                    'success': False,
                    'message': message
                }), 400
            
            # Get updated profile
            profile = UserProfile.get_profile_by_user(user_id)
            user = User.get_user_by_id(user_id)
            
            logger.info(f"Profile updated for user: {user_id}")
            
            return jsonify({
                'success': True,
                'message': 'Profile updated successfully',
                'data': {
                    'user_id': user['id'],
                    'name': user['name'],
                    'email': user['email'],
                    'profile': profile
                }
            }), 200
    
    except Exception as e:
        logger.error(f"Error in user profile: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500


# ============================================================
# ENDPOINT 3: DELETE ACCOUNT
# ============================================================

@user_bp.route('/account', methods=['DELETE'])
def delete_account():
    """
    Delete user account and all related data
    Deletes: user, profile, appointments, locations
    """
    try:
        # Verify token and get user_id
        token = JWTHandler.extract_token_from_header(request)
        if not token:
            return jsonify({
                'success': False,
                'message': 'No token provided'
            }), 401
        
        user_id = JWTHandler.verify_token(token)
        if user_id is None:
            return jsonify({
                'success': False,
                'message': 'Invalid or expired token'
            }), 401
        
        # Verify user exists
        user = User.get_user_by_id(user_id)
        if not user:
            return jsonify({
                'success': False,
                'message': 'User not found'
            }), 404
        
        # Delete account and all related data
        success, message = AccountService.delete_account(user_id)
        
        if success:
            logger.info(f"Account deleted successfully: {user_id}")
            return jsonify({
                'success': True,
                'message': 'Account deleted successfully'
            }), 200
        else:
            return jsonify({
                'success': False,
                'message': message
            }), 400
    
    except Exception as e:
        logger.error(f"Error deleting account: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500