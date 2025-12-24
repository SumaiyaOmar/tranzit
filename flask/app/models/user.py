from app.database import db
from werkzeug.security import generate_password_hash, check_password_hash
import datetime
import logging

logger = logging.getLogger(__name__)

class User:
    """User model"""
    
    @staticmethod
    def create_user(name, national_id, email, password):
        """
        Create a new user
        Returns: (user_id, message) - user_id if success, None if failed
        """
        try:
            cursor = db.get_cursor()
            
            # Check if email already exists
            cursor.execute("SELECT id FROM users WHERE email = %s", (email,))
            existing_email = cursor.fetchone()
            
            if existing_email:
                return None, "Email already exists"
            
            # Check if national_id already exists
            cursor.execute("SELECT id FROM users WHERE national_id = %s", (national_id,))
            existing_id = cursor.fetchone()
            
            if existing_id:
                return None, "National ID already exists"
            
            # Hash password
            hashed_password = generate_password_hash(password, method='pbkdf2:sha256')
            
            # Insert user
            cursor.execute("""
                INSERT INTO users (name, national_id, email, password, created_at)
                VALUES (%s, %s, %s, %s, %s)
            """, (name, national_id, email, hashed_password, datetime.datetime.now()))
            
            db.commit()
            
            # Get the newly created user ID
            cursor.execute("SELECT LAST_INSERT_ID() as id")
            result = cursor.fetchone()
            user_id = result['id'] if result else None
            
            logger.info(f"User created successfully: {user_id}")
            return user_id, "User created successfully"
        
        except Exception as e:
            db.rollback()
            logger.error(f"Error creating user: {str(e)}")
            return None, f"Error creating user: {str(e)}"
    
    @staticmethod
    def get_user_by_email(email):
        """
        Get user by email
        Returns: user dict or None
        """
        try:
            cursor = db.get_cursor()
            cursor.execute("SELECT id, name, email, password FROM users WHERE email = %s", (email,))
            user = cursor.fetchone()
            return user
        except Exception as e:
            logger.error(f"Error getting user by email: {str(e)}")
            return None
    
    @staticmethod
    def get_user_by_id(user_id):
        """
        Get user by ID
        Returns: user dict or None
        """
        try:
            cursor = db.get_cursor()
            cursor.execute("SELECT id, name, email, national_id FROM users WHERE id = %s", (user_id,))
            user = cursor.fetchone()
            return user
        except Exception as e:
            logger.error(f"Error getting user by ID: {str(e)}")
            return None
    
    @staticmethod
    def verify_password(stored_password_hash, provided_password):
        """
        Verify password
        Returns: True if password matches, False otherwise
        """
        try:
            return check_password_hash(stored_password_hash, provided_password)
        except Exception as e:
            logger.error(f"Error verifying password: {str(e)}")
            return False