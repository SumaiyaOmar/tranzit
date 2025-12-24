from app.database import db
import logging

logger = logging.getLogger(__name__)

class UserLocation:
    """User Location model - 5 dummy points in Riyadh"""
    
    @staticmethod
    def get_all_locations():
        """
        Get all 5 user locations
        Returns: list of location dicts
        """
        try:
            cursor = db.get_cursor()
            cursor.execute("""
                SELECT id, name, latitude, longitude, area 
                FROM user_locations 
                ORDER BY id
            """)
            locations = cursor.fetchall()
            return locations if locations else []
        except Exception as e:
            logger.error(f"Error getting locations: {str(e)}")
            return []
    
    @staticmethod
    def get_location_by_id(location_id):
        """
        Get location by ID
        Returns: location dict or None
        """
        try:
            cursor = db.get_cursor()
            cursor.execute("""
                SELECT id, name, latitude, longitude, area 
                FROM user_locations 
                WHERE id = %s
            """, (location_id,))
            location = cursor.fetchone()
            return location
        except Exception as e:
            logger.error(f"Error getting location: {str(e)}")
            return None