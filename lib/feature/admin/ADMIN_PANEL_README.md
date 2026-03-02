# Admin Panel Documentation

## Overview
The Admin Panel is a comprehensive Flutter Web application designed for BoiShelf administrators to manage users, PDFs, AI processing costs, and content moderation.

## Features

### 1. Dashboard
The main overview page showing critical metrics:
- **Total Users**: Total registered users in the system
- **Premium Users**: Count of premium subscribers
- **PDFs Uploaded Today**: Daily PDF uploads
- **AI Requests Today**: AI processing requests made today
- **Audio Generated Today**: Text-to-speech generation count
- **Failed Processing**: Failed AI processing requests
- **Active Users Today**: Users active in the last 24 hours
- **Daily Cost**: Estimated AI API costs for today
- **Monthly Cost**: Total costs for current month
- **Token Usage**: Total tokens used this month

### 2. User Management
Complete user administration capabilities:
- **View All Users**: See complete user list with pagination
- **Search Users**: Search by email address
- **User Details**: See email, plan, upload count, AI usage, and estimated costs
- **Ban/Unban Users**: Restrict user access if needed
- **Plan Management**: Upgrade users to Premium or downgrade to Free
- **Usage Reset**: Reset usage limits for specific users

### 3. PDF Management
Monitor and manage uploaded PDFs:
- **Filter by Status**: View PDFs by processing status
  - Pending: Awaiting processing
  - Processing: Currently being processed
  - Completed: Successfully processed
  - Failed: Processing failed
- **View PDF Details**: File name, uploader, page count, file size
- **Delete PDFs**: Remove inappropriate or unwanted PDFs
- **Flag for Moderation**: Flag PDFs with a reason for content review

### 4. AI Processing Logs
Detailed logs of all AI operations:
- **Track PDF Processing**: See which PDFs were processed
- **Monitor Token Usage**: Track API token consumption
- **Processing Time**: Monitor AI response times
- **Error Tracking**: See error messages for failed requests
- **Cost Analysis**: Review cost per API call
- **Success Rate**: Monitor processing success/failure ratio

### 5. Analytics
Insights into platform usage:
- **Top Books**: Most uploaded PDF files
- **Top Topics**: Most generated content topics (Future feature)
- **Daily Active Users**: User engagement trends over 30 days
- **Retention Rate**: User retention percentage
- **Audio Usage**: Percentage of users using audio generation

### 6. Cost Monitoring
Critical for budget management:
- **Total Monthly Cost**: Accumulated costs this month
- **Daily Cost**: Today's estimated cost
- **Token Usage**: Current month's token consumption
- **Cost Tips**: Best practices for cost management
- **Real-time Alerts**: Get notified of unusual spending

### 7. Content Moderation
Community safety and compliance:
- **Moderation Guidelines**: Rules for content removal
- **Flag Management**: View and manage flagged PDFs
- **Spam Detection**: Identify suspicious upload patterns
- **Copyright Issues**: Remove copyrighted material
- **User Flagging**: Flag suspicious user accounts

## Setup Instructions

### 1. Firebase Configuration
Ensure your Firebase project has the following collections:
```
users/
  - email (string)
  - name (string)
  - plan (string: "Free" or "Premium")
  - uploadCount (number)
  - aiUsageCount (number)
  - audioGeneratedCount (number)
  - createdAt (timestamp)
  - lastActive (timestamp)
  - isBanned (boolean)
  - totalTokensUsed (number)
  - estimatedCost (number)
  - isAdmin (boolean) // Set to true for admin users

pdfs/
  - fileName (string)
  - uploadedBy (string)
  - uploaderEmail (string)
  - pageCount (number)
  - status (string: "pending", "processing", "completed", "failed")
  - uploadedAt (timestamp)
  - processedAt (timestamp)
  - fileSizeInMB (number)
  - errorMessage (string)
  - isDeleted (boolean)
  - flagReason (string)

aiProcessingLogs/
  - pdfId (string)
  - userId (string)
  - type (string: "textExtraction", "aiGeneration", "audioGeneration")
  - tokensUsed (number)
  - processingTimeMs (number)
  - success (boolean)
  - errorMessage (string)
  - estimatedCost (number)
  - timestamp (timestamp)
```

### 2. Admin User Setup
To make a user an admin:
1. Go to Firebase Console
2. Navigate to Firestore Database
3. Find the user document in `users` collection
4. Add/set field: `isAdmin: true`

### 3. Firebase Security Rules (Firestore)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Allow admins full access
    match /{document=**} {
      allow read, write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isAdmin == true;
    }
    
    // Allow users to read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Allow users to upload PDFs
    match /pdfs/{pdfId} {
      allow create: if request.auth != null;
      allow read, update, delete: if request.auth != null && 
        (resource.data.uploadedBy == request.auth.uid || 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isAdmin == true);
    }
    
    // Allow users to read AI logs (their own only, admins can read all)
    match /aiProcessingLogs/{logId} {
      allow create: if request.auth != null;
      allow read: if request.auth != null && 
        (resource.data.userId == request.auth.uid || 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isAdmin == true);
    }
  }
}
```

### 4. Accessing the Admin Panel
1. **From Profile Screen**: Add the AdminAccessButton widget
2. **Direct URL**: Navigate to `admin-dashboard` route if already authenticated as admin
3. **Authorization Check**: System automatically verifies admin status

## Code Integration

### Adding Admin Button to Profile Screen
```dart
import 'package:book/feature/admin/presentation/widgets/admin_access_button.dart';

// In your ProfileScreen widget:
AdminAccessButton(
  showAsIcon: true, // or false for button style
  padding: EdgeInsets.all(16),
)
```

### Programmatic Navigation to Admin Panel
```dart
import 'package:book/feature/admin/presentation/middlewares/admin_auth_middleware.dart';

// Check access and navigate
AdminAuthGuard.navigateToAdminPanel();
```

## API Costs Breakdown (Example)
- **Text Extraction**: $0.001 per page
- **AI Generation**: $0.01 per request
- **Audio Generation**: $0.05 per minute of audio
- **Multiple API calls**: Costs accumulate

## Best Practices

1. **Regular Monitoring**: Check dashboard daily for unusual patterns
2. **Cost Control**: Set up alerts for cost thresholds
3. **User Management**: Regularly review banned users and unban if appropriate
4. **Quality Control**: Review failed processing logs to identify issues
5. **Content Review**: Regularly check moderation queue
6. **Data Backup**: Regularly backup important data from admin panel
7. **Access Control**: Only provide admin access to trusted team members

## Troubleshooting

### Admin Panel Not Accessible
- Check if user has `isAdmin: true` in Firestore
- Verify Firebase authentication is working
- Check browser console for errors

### Missing Data in Dashboard
- Ensure Firestore collections have correct structure
- Check if security rules allow admin access
- Verify user has proper permissions

### Cost Calculations Incorrect
- Ensure `estimatedCost` field is properly set in logs
- Check timestamp format in database
- Verify API cost configuration

## Future Enhancements
- Real-time notifications for anomalies
- Advanced analytics with charts
- User behavior analysis
- Automated cost optimization recommendations
- Email alerts for critical issues
- Batch operations for user management
- Export reports to CSV/PDF
- API rate limiting dashboard
