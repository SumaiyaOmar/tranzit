from app.database import db
import datetime
import logging

logger = logging.getLogger(__name__)

class Appointment:
    """Appointment model - Track user submissions"""
    
    @staticmethod
    def create_appointment(user_id, hospital_id, doctor_id, symptoms, severity, color, appointment_time, alert_sent=False):
        """
        Create a new appointment with time slot
        Returns: (appointment_id, message)
        """
        try:
            cursor = db.get_cursor()
            
            cursor.execute("""
                INSERT INTO appointments 
                (user_id, hospital_id, doctor_id, symptoms, appointment_time, severity, color, alert_sent, status, created_at)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, (user_id, hospital_id, doctor_id, symptoms, appointment_time, severity, color, alert_sent, 'pending', datetime.datetime.now()))
            
            db.commit()
            
            cursor.execute("SELECT LAST_INSERT_ID() as id")
            result = cursor.fetchone()
            appointment_id = result['id'] if result else None
            
            logger.info(f"Appointment created: {appointment_id}")
            return appointment_id, "Appointment created successfully"
        
        except Exception as e:
            db.rollback()
            logger.error(f"Error creating appointment: {str(e)}")
            return None, f"Error creating appointment: {str(e)}"
    
    @staticmethod
    def get_appointments_by_user(user_id):
        """
        Get all appointments for a user
        Returns: list of appointment dicts
        """
        try:
            cursor = db.get_cursor()
            cursor.execute("""
                SELECT 
                    id,
                    user_id,
                    hospital_id,
                    doctor_id,
                    symptoms,
                    severity,
                    color,
                    alert_sent,
                    status,
                    created_at
                FROM appointments
                WHERE user_id = %s
                ORDER BY created_at DESC
            """, (user_id,))
            appointments = cursor.fetchall()
            return appointments if appointments else []
        except Exception as e:
            logger.error(f"Error getting appointments: {str(e)}")
            return []
    
    @staticmethod
    def get_appointment_by_id(appointment_id):
        """
        Get appointment by ID
        Returns: appointment dict or None
        """
        try:
            cursor = db.get_cursor()
            cursor.execute("""
                SELECT 
                    id,
                    user_id,
                    hospital_id,
                    doctor_id,
                    symptoms,
                    severity,
                    color,
                    alert_sent,
                    status,
                    created_at
                FROM appointments
                WHERE id = %s
            """, (appointment_id,))
            appointment = cursor.fetchone()
            return appointment
        except Exception as e:
            logger.error(f"Error getting appointment: {str(e)}")
            return None
    
    @staticmethod
    def update_appointment_status(appointment_id, status):
        """
        Update appointment status
        Returns: (success, message)
        """
        try:
            cursor = db.get_cursor()
            cursor.execute("""
                UPDATE appointments
                SET status = %s, updated_at = NOW()
                WHERE id = %s
            """, (status, appointment_id))
            
            db.commit()
            logger.info(f"Appointment {appointment_id} status updated to {status}")
            return True, "Status updated successfully"
        except Exception as e:
            db.rollback()
            logger.error(f"Error updating appointment: {str(e)}")
            return False, f"Error updating appointment: {str(e)}"