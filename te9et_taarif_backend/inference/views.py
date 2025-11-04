import cv2
import os
import shutil
from django.conf import settings
from django.core.files.storage import default_storage
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.parsers import MultiPartParser, FormParser
from inference_sdk import InferenceHTTPClient
from decouple import config

# Initialize Roboflow client
CLIENT = InferenceHTTPClient(
    api_url=config('ROBOFLOW_API_URL', default='https://detect.roboflow.com'),
    api_key=config('ROBOFLOW_API_KEY')
)

class PredictView(APIView):
    parser_classes = (MultiPartParser, FormParser)

    def post(self, request, *args, **kwargs):
        if 'file' not in request.FILES:
            return Response({"error": "No file uploaded"}, status=400)

        uploaded_file = request.FILES['file']
        file_name = uploaded_file.name
        file_path = os.path.join(settings.MEDIA_ROOT, file_name)

        # Save the uploaded image
        with open(file_path, 'wb') as destination:
            for chunk in uploaded_file.chunks():
                destination.write(chunk)

        try:
            # Run inference
            result = CLIENT.infer(file_path, model_id=config('ROBOFLOW_MODEL_ID', default='full_cid/1'))

            # Read the image with OpenCV
            image = cv2.imread(file_path)

            # Clone image before annotation to use for clean crops
            original_image = image.copy()
            cropped_image_urls = []

            i = 0
            for prediction in result.get("predictions", []):
                i += 1
                x, y, width, height = prediction["x"], prediction["y"], prediction["width"], prediction["height"]
                class_name, confidence = prediction["class"], prediction["confidence"]

                x1, y1 = int(x - width / 2), int(y - height / 2)
                x2, y2 = int(x + width / 2), int(y + height / 2)

                # Ensure coordinates are within image bounds
                x1 = max(0, x1)
                y1 = max(0, y1)
                x2 = min(original_image.shape[1], x2)
                y2 = min(original_image.shape[0], y2)

                # Crop from the original unmodified image
                cropped_image = original_image[y1:y2, x1:x2]

                # Save the cropped image
                cropped_filename = f"cropped_{i}_{file_name}"
                cropped_path = os.path.join(settings.MEDIA_ROOT, cropped_filename)
                cv2.imwrite(cropped_path, cropped_image)

                # Store image URLs
                cropped_image_urls.append(request.build_absolute_uri(settings.MEDIA_URL + cropped_filename))

                # Draw bounding box and label on original image (after cropping)
                cv2.rectangle(image, (x1, y1), (x2, y2), (0, 255, 0), 2)
                label = f"{class_name} {confidence:.2f}"
                cv2.putText(image, label, (x1, y1 - 10), cv2.FONT_HERSHEY_SIMPLEX, 0.5, (0, 255, 0), 2)

            # Save annotated image
            output_filename = f"output_{file_name}"
            output_path = os.path.join(settings.MEDIA_ROOT, output_filename)
            cv2.imwrite(output_path, image)

            return Response({
                "message": "Prediction complete",
                "output_image": request.build_absolute_uri(settings.MEDIA_URL + output_filename),
                "cropped_images": cropped_image_urls,
                "predictions": result["predictions"]
            })

        except Exception as e:
            return Response({"error": str(e)}, status=500)
