from sentence_transformers import SentenceTransformer
import numpy as np
from app.models.hospital import Hospital
from app.services.hospital_service import HospitalService
import logging

logger = logging.getLogger(__name__)

class SymptomService:
    """Symptom matching service using embeddings and cosine similarity"""
    
    # Load model once at class initialization
    _model = None
    
    @classmethod
    def _get_model(cls):
        """Load embedding model (lazy loading)"""
        if cls._model is None:
            try:
                logger.info("Loading embedding model...")
                cls._model = SentenceTransformer("sentence-transformers/all-MiniLM-L6-v2")
                logger.info("Embedding model loaded successfully")
            except Exception as e:
                logger.error(f"Error loading embedding model: {str(e)}")
                raise
        return cls._model
    
    @staticmethod
    def cosine_similarity(vec1, vec2):
        """
        Calculate cosine similarity between two vectors
        Returns: similarity score between 0 and 1
        """
        try:
            dot_product = np.dot(vec1, vec2)
            norm1 = np.linalg.norm(vec1)
            norm2 = np.linalg.norm(vec2)
            
            if norm1 == 0 or norm2 == 0:
                return 0.0
            
            similarity = dot_product / (norm1 * norm2)
            return float(similarity)
        except Exception as e:
            logger.error(f"Error calculating cosine similarity: {str(e)}")
            return 0.0
    
    @staticmethod
    def match_symptoms_to_hospitals(symptoms, user_latitude, user_longitude):
        """
        Match user symptoms to hospitals using embeddings
        
        Args:
            symptoms: user's symptom description (string)
            user_latitude: user's location latitude
            user_longitude: user's location longitude
        
        Returns: list of hospitals with match scores, sorted by score (highest first)
        """
        try:
            logger.info(f"Matching symptoms: {symptoms}")
            
            # Get embedding model
            model = SymptomService._get_model()
            
            # Convert symptoms to embedding
            symptom_embedding = model.encode([symptoms])[0]
            logger.info("Symptom embedding created")
            
            # Get all hospitals with distance and dynamic status
            hospitals = HospitalService.get_hospitals_with_distance(user_latitude, user_longitude)
            
            if not hospitals:
                logger.warning("No hospitals found")
                return []
            
            # Calculate similarity for each hospital
            for hospital in hospitals:
                # Get hospital specializations
                specializations = hospital.get('specializations', [])
                
                if not specializations:
                    hospital['similarity_score'] = 0.0
                    hospital['match_score'] = 0.0
                    continue
                
                # Convert specializations to embeddings
                spec_embeddings = model.encode(specializations)
                
                # Calculate similarity between symptoms and each specialization
                similarities = [
                    SymptomService.cosine_similarity(symptom_embedding, spec_emb)
                    for spec_emb in spec_embeddings
                ]
                
                # Use max similarity (best matching specialization)
                max_similarity = max(similarities) if similarities else 0.0
                hospital['similarity_score'] = float(round(max_similarity, 4))
                
                # Calculate overall match score using hospital_service
                match_score = HospitalService.calculate_match_score(
                    hospital,
                    max_similarity,
                    distance_weight=0.3,
                    similarity_weight=0.4,
                    availability_weight=0.3
                )
                hospital['match_score'] = match_score
            
            # Sort by match score (highest first)
            hospitals.sort(key=lambda x: x['match_score'], reverse=True)
            
            logger.info(f"Matched {len(hospitals)} hospitals, top match score: {hospitals[0]['match_score']}")
            return hospitals
        
        except Exception as e:
            logger.error(f"Error matching symptoms: {str(e)}")
            return []
    
    @staticmethod
    def get_top_hospitals(symptoms, user_latitude, user_longitude, top_n=3):
        """
        Get top N hospitals matching user symptoms
        
        Args:
            symptoms: user's symptom description
            user_latitude: user's location latitude
            user_longitude: user's location longitude
            top_n: number of top hospitals to return (default 3)
        
        Returns: list of top N hospitals with match scores
        """
        try:
            all_hospitals = SymptomService.match_symptoms_to_hospitals(
                symptoms,
                user_latitude,
                user_longitude
            )
            
            # Return top N
            top_hospitals = all_hospitals[:top_n]
            
            logger.info(f"Returning top {len(top_hospitals)} hospitals")
            return top_hospitals
        
        except Exception as e:
            logger.error(f"Error getting top hospitals: {str(e)}")
            return []