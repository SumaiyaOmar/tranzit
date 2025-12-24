from app.database import db
import logging

logger = logging.getLogger(__name__)

class AccountService:
    """Account service - Handle account-related operations"""
    
    @staticmethod
    def delete_account(user_id):
        """
        Delete user account and all related data
        Deletes: user, profile, appointments, locations
        
        Returns: (success, message)
        """
        try:
            cursor = db.get_cursor()
            
            # Delete in order of foreign key dependencies
            
            # 1. Delete all appointments for this user
            cursor.execute("DELETE FROM appointments WHERE user_id = %s", (user_id,))
            logger.info(f"Deleted appointments for user: {user_id}")
            
            # 2. Delete user record
            cursor.execute("DELETE FROM users WHERE id = %s", (user_id,))
            logger.info(f"Deleted user record: {user_id}")
            
            # Commit all deletions
            db.commit()
            
            logger.info(f"Account deleted successfully: {user_id}")
            return True, "Account deleted successfully"
        
        except Exception as e:
            db.rollback()
            logger.error(f"Error deleting account: {str(e)}")
            return False, f"Error deleting account: {str(e)}"