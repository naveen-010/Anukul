"""Prepare a fixed demo from the supplied clip; never analyzes user input at runtime.

Run with mediapipe and opencv-python-headless installed. Outputs are reproducible
landmarks/2D measurements, not validated technique scores or coaching labels.
"""
import argparse
import hashlib
import json
import math
from pathlib import Path

import cv2
import mediapipe as mp
import numpy as np

parser = argparse.ArgumentParser()
parser.add_argument('video')
parser.add_argument('--model', required=True)
parser.add_argument('--output', required=True)
args = parser.parse_args()
capture = cv2.VideoCapture(args.video)
fps = capture.get(cv2.CAP_PROP_FPS)
width = int(capture.get(cv2.CAP_PROP_FRAME_WIDTH))
height = int(capture.get(cv2.CAP_PROP_FRAME_HEIGHT))
count = int(capture.get(cv2.CAP_PROP_FRAME_COUNT))
sample_interval_ms = 1000 / 15
frames, right, left = [], [], []

def reliable(p):
    return p.visibility >= .65 and p.presence >= .65 and 0 <= p.x <= 1 and 0 <= p.y <= 1

def angle(points, indices):
    p = [points[i] for i in indices]
    if not all(reliable(v) for v in p):
        return None
    a = np.array([(p[0].x-p[1].x)*width, (p[0].y-p[1].y)*height])
    b = np.array([(p[2].x-p[1].x)*width, (p[2].y-p[1].y)*height])
    denominator = np.linalg.norm(a)*np.linalg.norm(b)
    return math.degrees(math.acos(float(np.clip(np.dot(a,b)/denominator, -1, 1)))) if denominator > 64 else None

options = mp.tasks.vision.PoseLandmarkerOptions(
    base_options=mp.tasks.BaseOptions(model_asset_path=args.model),
    running_mode=mp.tasks.vision.RunningMode.VIDEO, num_poses=2)
with mp.tasks.vision.PoseLandmarker.create_from_options(options) as model:
    next_sample_ms = 0
    while True:
        ok, frame = capture.read()
        if not ok:
            break
        # This source is variable frame rate: use presentation timestamps,
        # never frame_index / average_fps, to keep replay overlays aligned.
        ms = round(capture.get(cv2.CAP_PROP_POS_MSEC))
        if ms >= next_sample_ms:
            next_sample_ms = ms + sample_interval_ms
            result = model.detect_for_video(mp.Image(image_format=mp.ImageFormat.SRGB, data=cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)), ms)
            points = result.pose_landmarks[0] if len(result.pose_landmarks) == 1 else []
            frames.append({'ms': ms, 'people': len(result.pose_landmarks), 'points': [[round(p.x,6), round(p.y,6), round(p.visibility,6), round(p.presence,6)] for p in points]})
            if points:
                for target, indices in [(right,[12,14,16]), (left,[11,13,15])]:
                    value = angle(points, indices)
                    if value is not None:
                        target.append(value)
capture.release()

def stats(values):
    return {'low': round(float(np.percentile(values,5)),1), 'high': round(float(np.percentile(values,95)),1), 'coverage': round(len(values)/len(frames),4)} if values else None

data = {
    'source': Path(args.video).name,
    'sourceSha256': hashlib.sha256(Path(args.video).read_bytes()).hexdigest(),
    'model': 'MediaPipe Pose Landmarker Full float16 v1',
    'mediapipeVersion': mp.__version__,
    'sampleIntervalMs': sample_interval_ms,
    'pose': {'durationMs': round(count/fps*1000), 'width': width, 'height': height, 'frames': frames},
    'metrics': {'rightElbow': stats(right), 'leftElbow': stats(left), 'detectedFrames': sum(bool(f['points']) for f in frames), 'sampledFrames': len(frames)},
    'disclaimer': 'Prepared sample, identical for every input. Image-plane estimates from this clip only; not a validated technique or injury assessment.',
}
Path(args.output).parent.mkdir(parents=True, exist_ok=True)
Path(args.output).write_text(json.dumps(data, separators=(',',':')))
print(json.dumps({k:v for k,v in data.items() if k != 'pose'}, indent=2))
