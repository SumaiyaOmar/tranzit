import random
from datetime import datetime, timedelta
import logging

logger = logging.getLogger(__name__)

class TimeSlotGenerator:
    """Generate available appointment time slots based on hospital crowdedness"""
    
    # Hospital operation hours
    START_HOUR = 9  # 09:00 AM
    END_HOUR = 17   # 05:00 PM
    SLOT_DURATION = 1  # 1 hour slots
    
    @staticmethod
    def generate_slots(hospital_status):
        """
        Generate available time slots based on hospital status (crowdedness)
        
        Args:
            hospital_status: 'green', 'yellow', or 'red'
        
        Returns:
            list of time strings (e.g., ['09:00', '10:30', '14:00'])
        """
        try:
            # Determine number of slots based on crowdedness
            if hospital_status == 'green':
                # Low crowded - more slots available
                num_slots = random.randint(8, 10)
            elif hospital_status == 'yellow':
                # Medium crowded - medium slots
                num_slots = random.randint(5, 7)
            elif hospital_status == 'red':
                # High crowded - few slots
                num_slots = random.randint(2, 3)
            else:
                num_slots = 5  # Default
            
            # Generate all possible time slots in a day
            all_slots = TimeSlotGenerator._get_all_possible_slots()
            
            # Randomly select available slots
            available_slots = random.sample(all_slots, min(num_slots, len(all_slots)))
            
            # Sort slots chronologically
            available_slots.sort()
            
            logger.info(f"Generated {len(available_slots)} slots for {hospital_status} hospital")
            return available_slots
        
        except Exception as e:
            logger.error(f"Error generating slots: {str(e)}")
            return []
    
    @staticmethod
    def _get_all_possible_slots():
        """
        Get all possible time slots in a day
        Returns: list of time strings (e.g., ['09:00', '09:30', '10:00', ...])
        """
        slots = []
        current_hour = TimeSlotGenerator.START_HOUR
        current_minute = 0
        
        while current_hour < TimeSlotGenerator.END_HOUR:
            time_str = f"{current_hour:02d}:{current_minute:02d}"
            slots.append(time_str)
            
            # Add 30 minutes for next slot
            current_minute += 30
            if current_minute >= 60:
                current_minute = 0
                current_hour += 1
        
        return slots
    
    @staticmethod
    def validate_time_slot(time_slot):
        """
        Validate if time slot is in valid format HH:MM
        Returns: True if valid, False otherwise
        """
        try:
            datetime.strptime(time_slot, '%H:%M')
            return True
        except ValueError:
            return False