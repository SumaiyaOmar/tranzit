from flask import Blueprint, jsonify, request
from app.models.hospital import Hospital
from app.models.user_location import UserLocation
from app.services.hospital_service import HospitalService
from app.utils.time_slot_generator import TimeSlotGenerator
import logging

test_bp = Blueprint('test', __name__, url_prefix='/api/test')
logger = logging.getLogger(__name__)

# ============================================================
# TEST 1: Get all user locations
# ============================================================

@test_bp.route('/locations', methods=['GET'])
def get_locations():
    """
    Get all 5 user locations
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
        logger.error(f"Error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500


# ============================================================
# TEST 2: Get all hospitals with distance from a location
# ============================================================

@test_bp.route('/hospitals-with-distance', methods=['POST'])
def get_hospitals_with_distance():
    """
    Get all hospitals with calculated distance from user location
    Expected JSON: {
        "user_latitude": 24.7500,
        "user_longitude": 46.6500
    }
    """
    try:
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'message': 'No data provided'
            }), 400
        
        user_lat = data.get('user_latitude')
        user_lon = data.get('user_longitude')
        
        if user_lat is None or user_lon is None:
            return jsonify({
                'success': False,
                'message': 'user_latitude and user_longitude are required'
            }), 400
        
        hospitals = HospitalService.get_hospitals_with_distance(user_lat, user_lon)
        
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
        logger.error(f"Error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500


# ============================================================
# TEST 3: Get hospital details with time slots
# ============================================================

@test_bp.route('/hospital/<int:hospital_id>/slots', methods=['GET'])
def get_hospital_slots(hospital_id):
    """
    Get hospital details with available appointment time slots
    """
    try:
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
        logger.error(f"Error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500


# ============================================================
# TEST 4: Generate time slots for specific hospital status
# ============================================================

@test_bp.route('/generate-slots', methods=['POST'])
def generate_slots():
    """
    Generate time slots for a hospital status
    Expected JSON: {
        "hospital_status": "green" (or "yellow" or "red")
    }
    """
    try:
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'message': 'No data provided'
            }), 400
        
        hospital_status = data.get('hospital_status', 'green').lower()
        
        if hospital_status not in ['green', 'yellow', 'red']:
            return jsonify({
                'success': False,
                'message': 'hospital_status must be: green, yellow, or red'
            }), 400
        
        slots = TimeSlotGenerator.generate_slots(hospital_status)
        
        return jsonify({
            'success': True,
            'message': f'Generated {len(slots)} time slots',
            'hospital_status': hospital_status,
            'available_slots': slots,
            'count': len(slots)
        }), 200
    
    except Exception as e:
        logger.error(f"Error: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500