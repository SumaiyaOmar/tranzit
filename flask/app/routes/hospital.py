from flask import Blueprint, jsonify, request
from app.models.hospital import Hospital
from app.models.user_location import UserLocation
from app.services.hospital_service import HospitalService
from app.utils.jwt_handler import JWTHandler
import logging

hospital_bp = Blueprint('hospital', __name__, url_prefix='/api/hospitals')
logger = logging.getLogger(__name__)

# ============================================================
# ENDPOINT 1: GET ALL USER LOCATIONS
# ============================================================

@hospital_bp.route('/locations', methods=['GET'])
def get_all_locations():
    """
    Get all 5 user locations in Riyadh
    No authentication required
    """
    try:
        locations = UserLocation.get_all_locations()
        
        if not locations:
            return jsonify({
                'success': False,
                'message': 'No locations found'
            }), 404
        
        return jsonify({
            'success': True,
            'message': 'Locations retrieved successfully',
            'count': len(locations),
            'data': locations
        }), 200
    
    except Exception as e:
        logger.error(f"Error getting locations: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500


# ============================================================
# ENDPOINT 2: GET HOSPITALS WITH DISTANCE FROM USER LOCATION
# ============================================================

@hospital_bp.route('/nearby', methods=['POST'])
def get_nearby_hospitals():
    """
    Get all hospitals with calculated distance from user location
    Returns hospitals sorted by distance (nearest first)
    
    Expected JSON: {
        "user_latitude": 24.7500,
        "user_longitude": 46.6500
    }
    
    Returns top 5 hospitals sorted by distance
    """
    try:
        # Verify token
        token = JWTHandler.extract_token_from_header(request)
        if not token or JWTHandler.verify_token(token) is None:
            return jsonify({
                'success': False,
                'message': 'Unauthorized'
            }), 401
        
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'message': 'No data provided'
            }), 400
        
        user_latitude = data.get('user_latitude')
        user_longitude = data.get('user_longitude')
        
        if user_latitude is None or user_longitude is None:
            return jsonify({
                'success': False,
                'message': 'user_latitude and user_longitude are required'
            }), 400
        
        try:
            user_latitude = float(user_latitude)
            user_longitude = float(user_longitude)
        except ValueError:
            return jsonify({
                'success': False,
                'message': 'user_latitude and user_longitude must be numbers'
            }), 400
        
        # Get hospitals with dynamic status and distance
        hospitals = HospitalService.get_hospitals_with_distance(user_latitude, user_longitude)
        
        if not hospitals:
            return jsonify({
                'success': False,
                'message': 'No hospitals found'
            }), 404
        
        return jsonify({
            'success': True,
            'message': 'Hospitals retrieved successfully',
            'count': len(hospitals),
            'data': hospitals
        }), 200
    
    except Exception as e:
        logger.error(f"Error getting nearby hospitals: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500


# ============================================================
# ENDPOINT 3: GET HOSPITAL DETAILS WITH AVAILABLE TIME SLOTS
# ============================================================

@hospital_bp.route('/<int:hospital_id>/slots', methods=['GET'])
def get_hospital_with_slots(hospital_id):
    """
    Get hospital details with available appointment time slots
    Time slots are generated based on hospital status (crowdedness)
    
    Returns: Hospital details with list of available appointment times
    """
    try:
        # Verify token
        token = JWTHandler.extract_token_from_header(request)
        if not token or JWTHandler.verify_token(token) is None:
            return jsonify({
                'success': False,
                'message': 'Unauthorized'
            }), 401
        
        hospital = HospitalService.get_hospital_with_slots(hospital_id)
        
        if not hospital:
            return jsonify({
                'success': False,
                'message': 'Hospital not found'
            }), 404
        
        return jsonify({
            'success': True,
            'message': 'Hospital retrieved successfully',
            'data': hospital
        }), 200
    
    except Exception as e:
        logger.error(f"Error getting hospital with slots: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500


# ============================================================
# ENDPOINT 4: GET SINGLE HOSPITAL DETAILS
# ============================================================

@hospital_bp.route('/<int:hospital_id>', methods=['GET'])
def get_hospital_details(hospital_id):
    """
    Get single hospital details with doctors and specializations
    """
    try:
        # Verify token
        token = JWTHandler.extract_token_from_header(request)
        if not token or JWTHandler.verify_token(token) is None:
            return jsonify({
                'success': False,
                'message': 'Unauthorized'
            }), 401
        
        hospital = Hospital.get_hospital_by_id(hospital_id)
        
        if not hospital:
            return jsonify({
                'success': False,
                'message': 'Hospital not found'
            }), 404
        
        # Add dynamic status
        dynamic_status = HospitalService.get_dynamic_hospital_status()
        hospital['available_beds'] = dynamic_status['available_beds']
        hospital['waiting_time_minutes'] = dynamic_status['waiting_time_minutes']
        hospital['status'] = dynamic_status['status']
        
        return jsonify({
            'success': True,
            'message': 'Hospital retrieved successfully',
            'data': hospital
        }), 200
    
    except Exception as e:
        logger.error(f"Error getting hospital details: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500