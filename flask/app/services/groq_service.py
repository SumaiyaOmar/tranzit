import requests
import json
from app.config import Config
import logging

logger = logging.getLogger(__name__)

class GroqService:
    """Groq AI service - Medical condition analysis"""
    
    GROQ_API_URL = "https://api.groq.com/openai/v1/chat/completions"
    MODEL = "llama3-8b-8192"
    
    @staticmethod
    def analyze_symptoms(symptoms, hospital_name, hospital_specializations):
        """
        Use Groq AI to analyze symptoms and determine severity
        
        Args:
            symptoms: user's symptom description (string)
            hospital_name: matched hospital name
            hospital_specializations: list of hospital specializations
        
        Returns: dict with severity, color, alert_hospital, reason
        """
        try:
            # Build prompt for Groq
            specializations_str = ", ".join(hospital_specializations)
            
            prompt = f"""
You are a medical triage assistant. Analyze the following patient symptoms and provide severity assessment.

Patient Symptoms: {symptoms}

Matched Hospital: {hospital_name}
Hospital Specializations: {specializations_str}

Your tasks:
1. Assess condition severity (Mild / Moderate / Severe)
2. Assign a color code based on urgency (Green / Yellow / Red)
3. Decide if hospital must be alerted immediately (true/false)
4. Provide a brief medical reasoning

Color code rules:
- Green: Non-urgent, can wait, low severity
- Yellow: Moderate urgency, medium severity
- Red: High urgency, severe, requires immediate attention

Return ONLY valid JSON (no markdown, no extra text):
{{
 "severity": "Mild/Moderate/Severe",
 "color": "Green/Yellow/Red",
 "alert_hospital": true/false,
 "reason": "brief medical explanation"
}}
"""
            
            # Call Groq API
            headers = {
                "Authorization": f"Bearer {Config.GROQ_API_KEY}",
                "Content-Type": "application/json"
            }
            
            data = {
                "model": GroqService.MODEL,
                "messages": [
                    {"role": "user", "content": prompt}
                ],
                "temperature": 0.7,
                "max_tokens": 200
            }
            
            response = requests.post(
                GroqService.GROQ_API_URL,
                headers=headers,
                json=data,
                timeout=30
            )
            
            if response.status_code != 200:
                logger.error(f"Groq API error: {response.status_code} - {response.text}")
                return GroqService._default_response()
            
            response_json = response.json()
            
            if 'choices' not in response_json or len(response_json['choices']) == 0:
                logger.error("No choices in Groq response")
                return GroqService._default_response()
            
            # Extract response content
            content = response_json['choices'][0]['message']['content']
            
            # Parse JSON from response
            # Remove markdown code blocks if present
            content = content.strip()
            if content.startswith('```'):
                content = content.split('```')[1]
                if content.startswith('json'):
                    content = content[4:]
            
            analysis = json.loads(content)
            
            # Validate response
            required_fields = ['severity', 'color', 'alert_hospital', 'reason']
            if not all(field in analysis for field in required_fields):
                logger.error("Groq response missing required fields")
                return GroqService._default_response()
            
            logger.info(f"Groq analysis successful: {analysis['severity']} - {analysis['color']}")
            return analysis
        
        except json.JSONDecodeError as e:
            logger.error(f"Failed to parse Groq JSON response: {str(e)}")
            return GroqService._default_response()
        except requests.exceptions.Timeout:
            logger.error("Groq API timeout")
            return GroqService._default_response()
        except Exception as e:
            logger.error(f"Groq service error: {str(e)}")
            return GroqService._default_response()
    
    @staticmethod
    def _default_response():
        """
        Default response if Groq fails
        """
        return {
            "severity": "Moderate",
            "color": "Yellow",
            "alert_hospital": False,
            "reason": "Unable to analyze. Please consult with hospital staff."
        }