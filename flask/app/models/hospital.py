from app.database import db
import logging

logger = logging.getLogger(__name__)

class Hospital:
    """Hospital model"""
    
    @staticmethod
    def get_all_hospitals():
        """
        Get all hospitals with their specializations and status
        Returns: list of hospital dicts
        """
        try:
            cursor = db.get_cursor()
            
            query = """
                SELECT 
                    h.id,
                    h.name,
                    h.latitude,
                    h.longitude,
                    h.phone,
                    h.address,
                    h.rating,
                    h.total_beds,
                    h.image_url,
                    h.map_image_url,
                    hs.available_beds,
                    hs.waiting_time_minutes,
                    hs.status
                FROM hospitals h
                LEFT JOIN hospital_status hs ON h.id = hs.hospital_id
                ORDER BY h.id
            """
            
            cursor.execute(query)
            hospitals = cursor.fetchall()
            
            # Fetch specializations for each hospital
            for hospital in hospitals:
                hospital['specializations'] = Hospital.get_specializations(hospital['id'])
            
            return hospitals if hospitals else []
        except Exception as e:
            logger.error(f"Error getting hospitals: {str(e)}")
            return []
    
    @staticmethod
    def get_hospital_by_id(hospital_id):
        """
        Get hospital by ID with specializations and doctors
        Returns: hospital dict or None
        """
        try:
            cursor = db.get_cursor()
            
            query = """
                SELECT 
                    h.id,
                    h.name,
                    h.latitude,
                    h.longitude,
                    h.phone,
                    h.address,
                    h.rating,
                    h.total_beds,
                    h.image_url,
                    h.map_image_url,
                    hs.available_beds,
                    hs.waiting_time_minutes,
                    hs.status
                FROM hospitals h
                LEFT JOIN hospital_status hs ON h.id = hs.hospital_id
                WHERE h.id = %s
            """
            
            cursor.execute(query, (hospital_id,))
            hospital = cursor.fetchone()
            
            if hospital:
                hospital['specializations'] = Hospital.get_specializations(hospital_id)
                hospital['doctors'] = Hospital.get_doctors(hospital_id)
            
            return hospital
        except Exception as e:
            logger.error(f"Error getting hospital: {str(e)}")
            return None
    
    @staticmethod
    def get_specializations(hospital_id):
        """
        Get specializations for a hospital
        Returns: list of specialization strings
        """
        try:
            cursor = db.get_cursor()
            cursor.execute("""
                SELECT specialization 
                FROM hospital_specializations 
                WHERE hospital_id = %s
            """, (hospital_id,))
            specs = cursor.fetchall()
            return [spec['specialization'] for spec in specs] if specs else []
        except Exception as e:
            logger.error(f"Error getting specializations: {str(e)}")
            return []
    
    @staticmethod
    def get_doctors(hospital_id):
        """
        Get doctors for a hospital
        Returns: list of doctor dicts
        """
        try:
            cursor = db.get_cursor()
            cursor.execute("""
                SELECT 
                    id,
                    name,
                    specialization,
                    qualification,
                    experience_years,
                    available,
                    photo_url
                FROM hospital_doctors
                WHERE hospital_id = %s
            """, (hospital_id,))
            doctors = cursor.fetchall()
            return doctors if doctors else []
        except Exception as e:
            logger.error(f"Error getting doctors: {str(e)}")
            return []