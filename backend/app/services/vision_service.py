import cv2
import mediapipe as mp
from mediapipe.tasks import python
from mediapipe.tasks.python import vision
import numpy as np
import os

# Initialize the PoseLandmarker
base_options = python.BaseOptions(model_asset_path='pose_landmarker_lite.task')
options = vision.PoseLandmarkerOptions(
    base_options=base_options,
    output_segmentation_masks=False)

def calculate_angle(a, b, c):
    a = np.array(a) # First
    b = np.array(b) # Mid
    c = np.array(c) # End
    
    radians = np.arctan2(c[1]-b[1], c[0]-b[0]) - np.arctan2(a[1]-b[1], a[0]-b[0])
    angle = np.abs(radians*180.0/np.pi)
    
    if angle > 180.0:
        angle = 360 - angle
        
    return angle

def process_exercise_video(video_path: str, exercise_type: str) -> dict:
    counter = 0
    stage = None
    feedback = []

    if not os.path.exists('pose_landmarker_lite.task'):
        return {
            "exercise": exercise_type,
            "count": 0,
            "feedback": ["Server missing pose_landmarker_lite.task model file."]
        }

    with vision.PoseLandmarker.create_from_options(options) as landmarker:
        cap = cv2.VideoCapture(video_path)
        fps = cap.get(cv2.CAP_PROP_FPS)
        frame_timestamp_ms = 0
        
        while cap.isOpened():
            ret, frame = cap.read()
            if not ret:
                break
            
            # Convert frame to MediaPipe Image
            rgb_frame = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
            mp_image = mp.Image(image_format=mp.ImageFormat.SRGB, data=rgb_frame)
            
            # Timestamp required for video streams, but we can use the simple image mode for frames
            pose_result = landmarker.detect(mp_image)
            
            if pose_result.pose_landmarks:
                # Get the first person detected
                landmarks = pose_result.pose_landmarks[0]
                
                try:
                    if exercise_type == "squats":
                        # 23 = left_hip, 25 = left_knee, 27 = left_ankle
                        hip = [landmarks[23].x, landmarks[23].y]
                        knee = [landmarks[25].x, landmarks[25].y]
                        ankle = [landmarks[27].x, landmarks[27].y]
                        
                        angle = calculate_angle(hip, knee, ankle)
                        
                        if angle > 160:
                            stage = "up"
                        if angle < 100 and stage == "up":
                            stage = "down"
                            counter += 1
                            feedback.append("Good depth on squat.")
                            
                    elif exercise_type == "pushups":
                        # 11 = left_shoulder, 13 = left_elbow, 15 = left_wrist
                        shoulder = [landmarks[11].x, landmarks[11].y]
                        elbow = [landmarks[13].x, landmarks[13].y]
                        wrist = [landmarks[15].x, landmarks[15].y]
                        
                        angle = calculate_angle(shoulder, elbow, wrist)
                        
                        if angle > 160:
                            stage = "up"
                        if angle < 90 and stage == "up":
                            stage = "down"
                            counter += 1
                            feedback.append("Good pushup extension.")
                except IndexError:
                    pass
                
        cap.release()
    
    unique_feedback = list(set(feedback))
    if not unique_feedback:
        unique_feedback.append("Make sure your full body is visible in the frame.")
        
    return {
        "exercise": exercise_type,
        "count": counter,
        "feedback": unique_feedback
    }
