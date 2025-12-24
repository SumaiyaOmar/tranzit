from flask import Blueprint, jsonify, request
from app.models.appointment import Appointment
from app.models.user import User
from app.services.symptom_service import SymptomService
from app.services.groq_service import GroqService
from app.utils.time_slot_generator import TimeSlotGenerator
from app.utils.jwt_handler import JWTHandler
import logging

appointment_bp = Blueprint('appointment', __name__, url_prefix='/api/appointments')
logger = logging.getLogger(__name__)

# ============================================================
# ENDPOINT 1: SUBMIT SYMPTOMS & GET TOP 3 HOSPITALS
# ============================================================

@appointment_bp.route('/submit-symptoms', methods=['POST'])
def submit_symptoms():
    """
    Submit symptoms and get top 3 matching hospitals with AI analysis
    
    Expected JSON: {
        "symptoms": "chest pain, shortness of breath",
        "user_latitude": 24.7500,
        "user_longitude": 46.6500
    }
    
    Returns: Top 3 hospitals with match scores, severity analysis, and time slots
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
        
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'message': 'No data provided'
            }), 400
        
        symptoms = data.get('symptoms', '').strip()
        user_latitude = data.get('user_latitude')
        user_longitude = data.get('user_longitude')
        
        # Validation
        if not symptoms or len(symptoms) < 5:
            return jsonify({
                'success': False,
                'message': 'Symptoms description required (min 5 characters)'
            }), 400
        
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
                'message': 'Coordinates must be numbers'
            }), 400
        
        # Get top 3 matching hospitals
        logger.info(f"User {user_id} submitted symptoms: {symptoms}")
        top_hospitals = SymptomService.get_top_hospitals(
            symptoms,
            user_latitude,
            user_longitude,
            top_n=3
        )
        
        if not top_hospitals:
            return jsonify({
                'success': False,
                'message': 'No matching hospitals found'
            }), 404
        
        # Analyze each hospital with Groq AI
        results = []
        for rank, hospital in enumerate(top_hospitals, 1):
            # Get Groq analysis
            analysis = GroqService.analyze_symptoms(
                symptoms,
                hospital['name'],
                hospital['specializations']
            )
            
            # Get available time slots
            available_slots = TimeSlotGenerator.generate_slots(hospital['status'])
            
            hospital_result = {
                'rank': rank,
                'hospital': {
                    'id': hospital['id'],
                    'name': hospital['name'],
                    'specializations': hospital['specializations'],
                    'distance': hospital['distance'],
                    'available_beds': hospital['available_beds'],
                    'waiting_time_minutes': hospital['waiting_time_minutes'],
                    'status': hospital['status'],
                    'rating': hospital['rating'],
                    'phone': hospital['phone'],
                    'address': hospital['address'],
                    'image_url': hospital['image_url'],
                    'doctors': hospital.get('doctors', [])
                },
                'match_score': hospital['match_score'],
                'similarity_score': hospital['similarity_score'],
                'analysis': analysis,
                'available_slots': available_slots
            }
            results.append(hospital_result)
        
        return jsonify({
            'success': True,
            'message': 'Symptoms analyzed successfully',
            'user_id': user_id,
            'symptoms': symptoms,
            'top_3_hospitals': results
        }), 200
    
    except Exception as e:
        logger.error(f"Error submitting symptoms: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500


# ============================================================
# ENDPOINT 2: BOOK APPOINTMENT
# ============================================================

@appointment_bp.route('/book', methods=['POST'])
def book_appointment():
    """
    Book an appointment after selecting hospital and time slot
    
    Expected JSON: {
        "hospital_id": 1,
        "doctor_id": 5,
        "symptoms": "chest pain, shortness of breath",
        "appointment_time": "14:00"
    }
    
    Returns: Appointment confirmation with ID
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
        
        data = request.get_json()
        
        if not data:
            return jsonify({
                'success': False,
                'message': 'No data provided'
            }), 400
        
        hospital_id = data.get('hospital_id')
        doctor_id = data.get('doctor_id')
        symptoms = data.get('symptoms', '').strip()
        appointment_time = data.get('appointment_time', '')
        
        # Validation
        if not hospital_id or not doctor_id:
            return jsonify({
                'success': False,
                'message': 'hospital_id and doctor_id are required'
            }), 400
        
        if not symptoms or len(symptoms) < 5:
            return jsonify({
                'success': False,
                'message': 'Symptoms are required'
            }), 400
        
        if not appointment_time:
            return jsonify({
                'success': False,
                'message': 'appointment_time is required (format: HH:MM)'
            }), 400
        
        # Validate time slot format
        if not TimeSlotGenerator.validate_time_slot(appointment_time):
            return jsonify({
                'success': False,
                'message': 'Invalid time format. Use HH:MM (24-hour format)'
            }), 400
        
        # Analyze symptoms one more time to get severity and color
        from app.models.hospital import Hospital
        hospital = Hospital.get_hospital_by_id(hospital_id)
        
        if not hospital:
            return jsonify({
                'success': False,
                'message': 'Hospital not found'
            }), 404
        
        analysis = GroqService.analyze_symptoms(
            symptoms,
            hospital['name'],
            hospital['specializations']
        )
        
        severity = analysis.get('severity', 'Moderate')
        color = analysis.get('color', 'Yellow')
        alert_hospital = analysis.get('alert_hospital', False)
        
        # Create appointment
        appointment_id, message = Appointment.create_appointment(
            user_id=user_id,
            hospital_id=hospital_id,
            doctor_id=doctor_id,
            symptoms=symptoms,
            severity=severity,
            color=color,
            appointment_time=appointment_time,
            alert_sent=alert_hospital
        )
        
        if appointment_id is None:
            return jsonify({
                'success': False,
                'message': message
            }), 400
        
        logger.info(f"Appointment created: {appointment_id} for user {user_id}")
        
        # Get user info for response
        user = User.get_user_by_id(user_id)
        
        return jsonify({
            'success': True,
            'message': 'Appointment booked successfully',
            'appointment_id': appointment_id,
            'user_name': user['name'] if user else None,
            'hospital_name': hospital['name'],
            'appointment_time': appointment_time,
            'severity': severity,
            'color': color,
            'alert_hospital': alert_hospital,
            'alert_message': 'Hospital has been alerted!' if alert_hospital else 'Standard booking'
        }), 201
    
    except Exception as e:
        logger.error(f"Error booking appointment: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500


# ============================================================
# ENDPOINT 3: GET USER'S APPOINTMENT HISTORY
# ============================================================

@appointment_bp.route('/history', methods=['GET'])
def get_appointment_history():
    """
    Get all appointments for the logged-in user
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
        
        appointments = Appointment.get_appointments_by_user(user_id)
        
        return jsonify({
            'success': True,
            'message': 'Appointment history retrieved',
            'count': len(appointments),
            'data': appointments
        }), 200
    
    except Exception as e:
        logger.error(f"Error getting appointment history: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500


# ============================================================
# ENDPOINT 4: GET SINGLE APPOINTMENT DETAILS
# ============================================================

@appointment_bp.route('/<int:appointment_id>', methods=['GET'])
def get_appointment_details(appointment_id):
    """
    Get single appointment details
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
        
        appointment = Appointment.get_appointment_by_id(appointment_id)
        
        if not appointment:
            return jsonify({
                'success': False,
                'message': 'Appointment not found'
            }), 404
        
        # Verify user owns this appointment
        if appointment['user_id'] != user_id:
            return jsonify({
                'success': False,
                'message': 'Unauthorized'
            }), 403
        
        return jsonify({
            'success': True,
            'message': 'Appointment retrieved successfully',
            'data': appointment
        }), 200
    
    except Exception as e:
        logger.error(f"Error getting appointment: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500

# ============================================================
# ENDPOINT 5: MARK APPOINTMENT AS COMPLETED
# ============================================================

@appointment_bp.route('/<int:appointment_id>/mark-complete', methods=['PUT'])
def mark_appointment_complete(appointment_id):
    """
    Mark an appointment as completed
    Only works for appointments with status 'pending'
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
        
        # Get appointment
        appointment = Appointment.get_appointment_by_id(appointment_id)
        
        if not appointment:
            return jsonify({
                'success': False,
                'message': 'Appointment not found'
            }), 404
        
        # Verify user owns this appointment
        if appointment['user_id'] != user_id:
            return jsonify({
                'success': False,
                'message': 'Unauthorized'
            }), 403
        
        # Check if appointment is pending
        if appointment['status'] != 'pending':
            return jsonify({
                'success': False,
                'message': f'Cannot complete appointment with status: {appointment["status"]}'
            }), 400
        
        # Update status to completed
        success, message = Appointment.update_appointment_status(appointment_id, 'completed')
        
        if success:
            logger.info(f"Appointment {appointment_id} marked as completed by user {user_id}")
            return jsonify({
                'success': True,
                'message': 'Appointment marked as completed',
                'appointment_id': appointment_id,
                'status': 'completed'
            }), 200
        else:
            return jsonify({
                'success': False,
                'message': message
            }), 400
    
    except Exception as e:
        logger.error(f"Error marking appointment complete: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500
    

# ============================================================
# ENDPOINT 6: CANCEL APPOINTMENT
# ============================================================

@appointment_bp.route('/<int:appointment_id>/cancel', methods=['PUT'])
def cancel_appointment(appointment_id):
    """
    Cancel an appointment
    Only works for appointments with status 'pending'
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
        
        # Get appointment
        appointment = Appointment.get_appointment_by_id(appointment_id)
        
        if not appointment:
            return jsonify({
                'success': False,
                'message': 'Appointment not found'
            }), 404
        
        # Verify user owns this appointment
        if appointment['user_id'] != user_id:
            return jsonify({
                'success': False,
                'message': 'Unauthorized'
            }), 403
        
        # Check if appointment is pending
        if appointment['status'] != 'pending':
            return jsonify({
                'success': False,
                'message': f'Cannot cancel appointment with status: {appointment["status"]}'
            }), 400
        
        # Update status to cancelled
        success, message = Appointment.update_appointment_status(appointment_id, 'cancelled')
        
        if success:
            logger.info(f"Appointment {appointment_id} cancelled by user {user_id}")
            return jsonify({
                'success': True,
                'message': 'Appointment cancelled successfully',
                'appointment_id': appointment_id,
                'status': 'cancelled'
            }), 200
        else:
            return jsonify({
                'success': False,
                'message': message
            }), 400
    
    except Exception as e:
        logger.error(f"Error cancelling appointment: {str(e)}")
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500