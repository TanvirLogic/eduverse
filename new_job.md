fill up -> upload image select -> video select (Optional) -> create -> API calling start -> Then S3 bucket url got -> then in button Processing -> when got uploading image in button -> then uploading video in button -> then finalize the course api hit -> Redirect -> Manage Module Page


Upload Thumbnail and Intro 
Endpoint course/assets/upload , 

shcema notes 

thumbnailFilename*	string
example: thumbnail.jpg
thumbnailContentType*	string
example: image/jpeg
Only supported types are : 'image/jpeg', 'image/png', 'image/webp', 'image/avif'

videoFilename	string
example: intro.mp4
videoContentType	string
example: video/mp4
Only supported types are : 'video/mp4', 'video/quicktime', 'video/x-matroska', 'video/webm'

==================================

{
  "thumbnailFilename": "test1.avif",
  "thumbnailContentType": "image/avif",
  "videoFilename": "intro.mp4",
  "videoContentType": "video/mp4"
}

{
    "success": true,
    "statusCode": 201,
    "message": "Presigned URLs generated successfully",
    "data": {
        "data": {
            "thumbnail": {
                "uploadUrl": "https://eduverse-uploads.s3.ap-south-1.amazonaws.com/thumbnails/1ea957f5-c76f-424e-ad13-a6a1917005c5.avif?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Content-Sha256=UNSIGNED-PAYLOAD&X-Amz-Credential=AKIAWMPIE4TC6IK7Q46L%2F20260610%2Fap-south-1%2Fs3%2Faws4_request&X-Amz-Date=20260610T162204Z&X-Amz-Expires=3600&X-Amz-Signature=c1e138418ac9f1085e17f0c2cd634088b6fac4ca091f6942174f7944854fbbba&X-Amz-SignedHeaders=host&x-amz-checksum-crc32=AAAAAA%3D%3D&x-amz-sdk-checksum-algorithm=CRC32&x-id=PutObject",
                "fileUrl": "https://d3ptrmo399jwse.cloudfront.net/thumbnails/1ea957f5-c76f-424e-ad13-a6a1917005c5.avif",
                "expiresIn": "1 hour"
            },
            "video": {
                "uploadUrl": "https://eduverse-uploads.s3.ap-south-1.amazonaws.com/videos/7c9ec57b-cbdd-42b7-93a8-2921559acbf1.mp4?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Content-Sha256=UNSIGNED-PAYLOAD&X-Amz-Credential=AKIAWMPIE4TC6IK7Q46L%2F20260610%2Fap-south-1%2Fs3%2Faws4_request&X-Amz-Date=20260610T162204Z&X-Amz-Expires=86400&X-Amz-Signature=b0913578a835a2879f3a8aab41e2758b0a5e4993fb862cda2a62ec0d50a58772&X-Amz-SignedHeaders=host&x-amz-checksum-crc32=AAAAAA%3D%3D&x-amz-sdk-checksum-algorithm=CRC32&x-id=PutObject",
                "fileUrl": "https://d3ptrmo399jwse.cloudfront.net/videos/7c9ec57b-cbdd-42b7-93a8-2921559acbf1.mp4",
                "expiresIn": "24 hours"
            }
        }
    },
    "errors": null
}


{
    "success": false,
    "statusCode": 403,
    "message": "Access denied",
    "data": null,
    "errors": {
        "role": [
            "Only MENTOR can perform this action"
        ]
    }
}



Then Sucess API -> course endpoint 

schema notes 
title*	string
example: Complete Flutter Development
maxLength: 50
description*	string
example: Learn Flutter from scratch to advanced level
shortDescription*	string
example: A quick overview of Flutter development
maxLength: 100
requirements	string
example: Basic programming knowledge
thumbnailUrl*	string
example: https://cdn.../thumb.jpg
introVideoUrl	string
example: https://cdn.../intro.mp4
language	string
example: English
level*	string
example: BEGINNER
BEGINNER = 'BEGINNER',
INTERMEDIATE = 'INTERMEDIATE',
ADVANCED = 'ADVANCED'
type*	string
example: PAID
FREE = 'FREE',
PAID = 'PAID'
price*	number
example: 500
If type is free then should sent 0, 

====================================



{
  "title": "Complete Flutter Development",
  "description": "Learn Flutter from scratch to advanced level",
  "shortDescription": "A quick overview of Flutter development",
  "requirements": "Basic programming knowledge",
  "thumbnailUrl": "https://d3ptrmo399jwse.cloudfront.net/thumbnails/40ae7a2c-6b0b-4c4f-b7af-ab9c5d855f05.avif",
  "introVideoUrl": "https://d3ptrmo399jwse.cloudfront.net/videos/98b80e18-106e-4a97-a62c-520bd0f0d439.mp4",
  "language": "English",
  "level": "BEGINNER",
  "type": "PAID",
  "price": 500
}

and response 

{
    "success": true,
    "statusCode": 201,
    "message": "Course created successfully",
    "data": {
        "id": 1,
        "title": "Complete Flutter Development",
        "shortDescription": "A quick overview of Flutter development",
        "thumbnailUrl": "https://d3ptrmo399jwse.cloudfront.net/thumbnails/40ae7a2c-6b0b-4c4f-b7af-ab9c5d855f05.avif",
        "level": "BEGINNER",
        "type": "PAID",
        "price": 500,
        "status": "DRAFT",
        "createdAt": "2026-06-10T16:23:14.259Z"
    },
    "errors": null
}