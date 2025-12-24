from flask import Blueprint, jsonify, request
from app.models.hospital import Hospital
from app.services.hospital_service import HospitalService
from app.utils.jwt_handler import JWTHandler
import logging

hospital_profile_bp = Blueprint('hospital_profile', __name__, url_prefix='/api/hospitals')
logger = logging.getLogger(__name__)

# ============================================================
# ENDPOINT: GET HOSPITAL PROFILE (Full Details)
# ============================================================

@hospital_profile_bp.route('/<int:hospital_id>/profile', methods=['GET'])
def get_hospital_profile(hospital_id):
    """
    Get complete hospital profile with all information
    
    Returns: Hospital details including:
    - Basic info (name, address, phone, rating)
    - Specializations
    - Doctors with details
    - Real-time status (beds, waiting time)
    - Images
    """
    try:
        # Verify token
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
        
        # Get hospital details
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
        
        # Organize doctors by specialization
        doctors_by_spec = {}
        for doctor in hospital.get('doctors', []):
            spec = doctor['specialization']
            if spec not in doctors_by_spec:
                doctors_by_spec[spec] = []
            doctors_by_spec[spec].append(doctor)
        
        hospital['doctors_by_specialization'] = doctors_by_spec
        
        return jsonify({
            'success': True,
            'message': 'Hospital profile retrieved successfully',
            'data': hospital
        }), 200
    
    except Exception as e:
        logger.error(f"Error getting hospital profile: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500