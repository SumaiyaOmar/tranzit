from app.models.hospital import Hospital
from app.utils.time_slot_generator import TimeSlotGenerator
import math
import random
import logging

logger = logging.getLogger(__name__)

class HospitalService:
    """Hospital service - business logic"""
    
    @staticmethod
    def calculate_distance(lat1, lon1, lat2, lon2):
        """
        Calculate distance between two points using Haversine formula
        Returns: distance in kilometers
        """
        try:
            # Haversine formula
            R = 6371  # Earth's radius in km
            
            lat1_rad = math.radians(float(lat1))
            lat2_rad = math.radians(float(lat2))
            delta_lat = math.radians(float(lat2) - float(lat1))
            delta_lon = math.radians(float(lon2) - float(lon1))
            
            a = math.sin(delta_lat / 2) ** 2 + math.cos(lat1_rad) * math.cos(lat2_rad) * math.sin(delta_lon / 2) ** 2
            c = 2 * math.asin(math.sqrt(a))
            distance = R * c
            
            return float(round(distance, 2))
        except Exception as e:
            logger.error(f"Error calculating distance: {str(e)}")
            return 0.0
    
    @staticmethod
    def get_dynamic_hospital_status():
        """
        Generate random hospital status to simulate real-time changes
        Returns: dict with available_beds, waiting_time, status (green/yellow/red)
        """
        try:
            # Randomize available beds (0-150)
            available_beds = random.randint(5, 150)
            
            # Randomize waiting time (5-90 minutes)
            waiting_time_minutes = random.randint(5, 90)
            
            # Determine status based on beds availability
            if available_beds > 80:
                status = 'green'  # Plenty of beds
            elif available_beds > 30:
                status = 'yellow'  # Moderate beds
            else:
                status = 'red'  # Few beds
            
            return {
                'available_beds': available_beds,
                'waiting_time_minutes': waiting_time_minutes,
                'status': status
            }
        except Exception as e:
            logger.error(f"Error generating dynamic status: {str(e)}")
            return {
                'available_beds': 50,
                'waiting_time_minutes': 30,
                'status': 'yellow'
            }
    
    @staticmethod
    def get_hospitals_with_distance(user_latitude, user_longitude):
        """
        Get all hospitals with calculated distance from user location
        Returns: list of hospital dicts with distance and dynamic status
        """
        try:
            hospitals = Hospital.get_all_hospitals()
            
            for hospital in hospitals:
                # Calculate actual distance
                distance = HospitalService.calculate_distance(
                    float(user_latitude),
                    float(user_longitude),
                    float(hospital['latitude']),
                    float(hospital['longitude'])
                )
                hospital['distance'] = distance
                
                # Get dynamic status (randomized each time)
                dynamic_status = HospitalService.get_dynamic_hospital_status()
                hospital['available_beds'] = dynamic_status['available_beds']
                hospital['waiting_time_minutes'] = dynamic_status['waiting_time_minutes']
                hospital['status'] = dynamic_status['status']
            
            # Sort by distance (nearest first)
            hospitals.sort(key=lambda x: x['distance'])
            
            logger.info(f"Calculated distance for {len(hospitals)} hospitals with dynamic status")
            return hospitals
        except Exception as e:
            logger.error(f"Error getting hospitals with distance: {str(e)}")
            return []
    
    @staticmethod
    def get_hospital_with_slots(hospital_id):
        """
        Get hospital details with available appointment time slots
        Uses dynamic status (randomized each request)
        Returns: hospital dict with slots
        """
        try:
            hospital = Hospital.get_hospital_by_id(hospital_id)
            
            if not hospital:
                return None
            
            # Get dynamic status (randomized each time)
            dynamic_status = HospitalService.get_dynamic_hospital_status()
            hospital['available_beds'] = dynamic_status['available_beds']
            hospital['waiting_time_minutes'] = dynamic_status['waiting_time_minutes']
            hospital['status'] = dynamic_status['status']
            
            # Generate time slots based on dynamic hospital status
            available_slots = TimeSlotGenerator.generate_slots(hospital['status'])
            hospital['available_slots'] = available_slots
            
            logger.info(f"Generated {len(available_slots)} slots for hospital {hospital_id} (status: {hospital['status']})")
            return hospital
        except Exception as e:
            logger.error(f"Error getting hospital with slots: {str(e)}")
            return None
    
    @staticmethod
    def calculate_match_score(hospital, symptom_similarity_score, distance_weight=0.3, similarity_weight=0.4, availability_weight=0.3):
        """
        Calculate overall match score for a hospital
        
        Factors:
        - Symptom similarity (0-1): How well specializations match symptoms
        - Distance (0-1): Closer = higher score
        - Availability (0-1): More beds = higher score
        
        Returns: score between 0-100
        """
        try:
            # Distance score (inverse - closer is better)
            max_distance = 50  # km
            distance_score = max(0, 1 - (hospital['distance'] / max_distance))
            
            # Availability score
            max_beds = 120
            available_beds = hospital.get('available_beds', 0)
            availability_score = min(1, available_beds / max_beds)
            
            # Symptom similarity score (0-1, already calculated)
            similarity_score = symptom_similarity_score
            
            # Weighted total
            total_score = (
                (similarity_score * similarity_weight) +
                (distance_score * distance_weight) +
                (availability_score * availability_weight)
            ) * 100
            
            return float(round(total_score, 2))
        except Exception as e:
            logger.error(f"Error calculating match score: {str(e)}")
            return 0.0