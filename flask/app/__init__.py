from flask import Flask
from flask_cors import CORS
from app.config import Config
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

def create_app():
    """Flask app factory"""
    app = Flask(__name__)
    
    # Load configuration
    app.config.from_object(Config)
    
    # Enable CORS
    CORS(app)
    
    # Register blueprints
    from app.routes.auth import auth_bp
    from app.routes.hospital import hospital_bp
    from app.routes.hospital_profile import hospital_profile_bp
    from app.routes.user import user_bp
    from app.routes.appointment import appointment_bp
    from app.routes.test import test_bp
    app.register_blueprint(auth_bp)
    app.register_blueprint(hospital_bp)
    app.register_blueprint(hospital_profile_bp)
    app.register_blueprint(user_bp)
    app.register_blueprint(appointment_bp)
    app.register_blueprint(test_bp)
    
    # Error handlers
    @app.errorhandler(404)
    def not_found(error):
        return {'success': False, 'message': 'Resource not found'}, 404
    
    @app.errorhandler(500)
    def internal_error(error):
        return {'success': False, 'message': 'Internal server error'}, 500
    
    logger.info("Flask app created successfully")
    return app