from app.supabase_client import supabase_admin
from uuid import uuid4
from pathlib import Path

BUCKET_NAME = "recipe-images"

ALLOWED_TYPES = {"image/jpeg": ".jpg", "image/png": ".png", "image/webp": ".webp"}

MAX_FILE_SIZE = 5 * 1024 * 1024  # 5 MB


def upload_image(file_data: bytes, content_type: str, folder: str):

    # Check image format.
    if content_type not in ALLOWED_TYPES:
        raise ValueError("Only JPG, PNG and WEBP images are allowed")

    # Check image size.
    if not file_data:
        raise ValueError("The uploaded image is empty")

    if len(file_data) > MAX_FILE_SIZE:
        raise ValueError("Image size must not exceed 5 MB")

    # Generate a unique filename.
    extension = ALLOWED_TYPES[content_type]
    filename = f"{uuid4()}{extension}"

    # Organize image inside its folder.
    file_path = f"{folder}/{filename}"

    # Upload to Supabase Storage.
    supabase_admin.storage.from_(BUCKET_NAME).upload(
        file_path, file_data, file_options={"content-type": content_type}
    )

    # Generate public URL.
    image_url = supabase_admin.storage.from_(BUCKET_NAME).get_public_url(file_path)

    return {"url": image_url, "path": file_path}


def delete_image(file_path: str):

    supabase_admin.storage.from_(BUCKET_NAME).remove([file_path])

    return {"message": "Image deleted successfully"}
