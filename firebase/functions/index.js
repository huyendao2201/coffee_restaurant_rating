/**
 * Firebase Cloud Functions for Push Notifications
 * 
 * Deploy: firebase deploy --only functions
 */

const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

/**
 * Trigger: When a new review is created
 * Action: Send notification to place owner
 */
exports.onNewReview = functions.firestore
  .document('reviews/{reviewId}')
  .onCreate(async (snapshot, context) => {
    try {
      const review = snapshot.data();
      const reviewId = context.params.reviewId;
      
      if (!review || !review.placeId) {
        console.log('Invalid review data');
        return null;
      }

      // Get place info
      const placeDoc = await db.collection('places').doc(review.placeId).get();
      if (!placeDoc.exists) {
        console.log('Place not found');
        return null;
      }

      const place = placeDoc.data();
      const ownerId = place.ownerId;

      // Don't notify if owner reviews their own place
      if (ownerId === review.userId) {
        console.log('Owner reviewed their own place, skipping notification');
        return null;
      }

      // Get owner's FCM token
      const ownerDoc = await db.collection('users').doc(ownerId).get();
      if (!ownerDoc.exists) {
        console.log('Owner not found');
        return null;
      }

      const owner = ownerDoc.data();
      const fcmToken = owner.fcmToken;

      if (!fcmToken) {
        console.log('Owner has no FCM token');
        return null;
      }

      // Get reviewer name
      let reviewerName = 'Người dùng';
      if (review.userId) {
        const reviewerDoc = await db.collection('users').doc(review.userId).get();
        if (reviewerDoc.exists) {
          reviewerName = reviewerDoc.data().name || 'Người dùng';
        }
      }

      // Send notification
      const message = {
        token: fcmToken,
        notification: {
          title: `⭐ Đánh giá mới cho ${place.name}`,
          body: `${reviewerName} đã đánh giá ${review.rating.toFixed(1)} sao`,
        },
        data: {
          type: 'new_review',
          placeId: review.placeId,
          reviewId: reviewId,
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'reviews_channel',
            icon: '@mipmap/ic_launcher',
          },
        },
        apns: {
          payload: {
            aps: {
              badge: 1,
              sound: 'default',
            },
          },
        },
      };

      await messaging.send(message);
      console.log(`Notification sent to owner ${ownerId} for review ${reviewId}`);

      // Save notification to Firestore for in-app display
      await db.collection('notifications').add({
        userId: ownerId,
        type: 'new_review',
        title: `⭐ Đánh giá mới cho ${place.name}`,
        body: `${reviewerName} đã đánh giá ${review.rating.toFixed(1)} sao`,
        placeId: review.placeId,
        reviewId: reviewId,
        isRead: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return null;
    } catch (error) {
      console.error('Error sending notification:', error);
      return null;
    }
  });

/**
 * Trigger: When owner replies to a review
 * Action: Send notification to reviewer
 */
exports.onOwnerReply = functions.firestore
  .document('reviews/{reviewId}')
  .onUpdate(async (change, context) => {
    try {
      const before = change.before.data();
      const after = change.after.data();
      const reviewId = context.params.reviewId;

      // Check if ownerReply was added
      if (before.ownerReply || !after.ownerReply) {
        return null; // No new reply
      }

      const reviewerId = after.userId;
      if (!reviewerId) {
        console.log('No reviewer ID');
        return null;
      }

      // Get reviewer's FCM token
      const reviewerDoc = await db.collection('users').doc(reviewerId).get();
      if (!reviewerDoc.exists) {
        console.log('Reviewer not found');
        return null;
      }

      const reviewer = reviewerDoc.data();
      const fcmToken = reviewer.fcmToken;

      if (!fcmToken) {
        console.log('Reviewer has no FCM token');
        return null;
      }

      // Get place info
      const placeDoc = await db.collection('places').doc(after.placeId).get();
      const placeName = placeDoc.exists ? placeDoc.data().name : 'Quán';

      // Send notification
      const message = {
        token: fcmToken,
        notification: {
          title: `💬 Phản hồi từ ${placeName}`,
          body: `Chủ quán đã trả lời đánh giá của bạn`,
        },
        data: {
          type: 'owner_reply',
          placeId: after.placeId,
          reviewId: reviewId,
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'reviews_channel',
            icon: '@mipmap/ic_launcher',
          },
        },
        apns: {
          payload: {
            aps: {
              badge: 1,
              sound: 'default',
            },
          },
        },
      };

      await messaging.send(message);
      console.log(`Reply notification sent to reviewer ${reviewerId}`);

      // Save notification to Firestore for in-app display
      await db.collection('notifications').add({
        userId: reviewerId,
        type: 'owner_reply',
        title: `💬 Phản hồi từ ${placeName}`,
        body: `Chủ quán đã trả lời đánh giá của bạn`,
        placeId: after.placeId,
        reviewId: reviewId,
        isRead: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return null;
    } catch (error) {
      console.error('Error sending reply notification:', error);
      return null;
    }
  });

/**
 * Trigger: When a place is approved by admin
 * Action: Send notification to place owner
 */
exports.onPlaceApproved = functions.firestore
  .document('places/{placeId}')
  .onUpdate(async (change, context) => {
    try {
      const before = change.before.data();
      const after = change.after.data();
      const placeId = context.params.placeId;

      // Check if place was just approved
      if (before.isApproved || !after.isApproved) {
        return null;
      }

      const ownerId = after.ownerId;
      if (!ownerId) {
        return null;
      }

      // Get owner's FCM token
      const ownerDoc = await db.collection('users').doc(ownerId).get();
      if (!ownerDoc.exists) {
        return null;
      }

      const owner = ownerDoc.data();
      const fcmToken = owner.fcmToken;

      if (!fcmToken) {
        return null;
      }

      // Send notification
      const message = {
        token: fcmToken,
        notification: {
          title: `✅ Quán đã được duyệt!`,
          body: `${after.name} đã được admin phê duyệt và hiển thị công khai`,
        },
        data: {
          type: 'place_approved',
          placeId: placeId,
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'reviews_channel',
            icon: '@mipmap/ic_launcher',
          },
        },
        apns: {
          payload: {
            aps: {
              badge: 1,
              sound: 'default',
            },
          },
        },
      };

      await messaging.send(message);
      console.log(`Approval notification sent to owner ${ownerId}`);

      // Save notification to Firestore for in-app display
      await db.collection('notifications').add({
        userId: ownerId,
        type: 'place_approved',
        title: `✅ Quán đã được duyệt!`,
        body: `${after.name} đã được admin phê duyệt và hiển thị công khai`,
        placeId: placeId,
        isRead: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return null;
    } catch (error) {
      console.error('Error sending approval notification:', error);
      return null;
    }
  });

/**
 * Trigger: When a new report is created
 * Action: Send notification to all admins
 */
exports.onNewReport = functions.firestore
  .document('reports/{reportId}')
  .onCreate(async (snapshot, context) => {
    try {
      const report = snapshot.data();
      const reportId = context.params.reportId;

      if (!report) {
        console.log('Invalid report data');
        return null;
      }

      // Get all admin users
      const adminsSnapshot = await db.collection('users')
        .where('role', '==', 'admin')
        .get();

      if (adminsSnapshot.empty) {
        console.log('No admins found');
        return null;
      }

      // Get place name if placeId exists
      let placeName = '';
      if (report.placeId) {
        const placeDoc = await db.collection('places').doc(report.placeId).get();
        if (placeDoc.exists) {
          placeName = placeDoc.data().name;
        }
      }

      // Send notification to each admin
      const notifications = [];
      for (const adminDoc of adminsSnapshot.docs) {
        const admin = adminDoc.data();
        const fcmToken = admin.fcmToken;

        if (fcmToken) {
          const message = {
            token: fcmToken,
            notification: {
              title: '🚨 Báo cáo mới',
              body: placeName ? `Có báo cáo mới về ${placeName}` : 'Có báo cáo mới cần xử lý',
            },
            data: {
              type: 'report_received',
              reportId: reportId,
              placeId: report.placeId || '',
            },
            android: {
              priority: 'high',
              notification: {
                channelId: 'reports_channel',
                icon: '@mipmap/ic_launcher',
              },
            },
          };

          notifications.push(messaging.send(message));

          // Save notification to Firestore
          notifications.push(db.collection('notifications').add({
            userId: adminDoc.id,
            type: 'report_received',
            title: '🚨 Báo cáo mới',
            body: placeName ? `Có báo cáo mới về ${placeName}` : 'Có báo cáo mới cần xử lý',
            placeId: report.placeId || null,
            reportId: reportId,
            isRead: false,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
          }));
        }
      }

      await Promise.all(notifications);
      console.log(`Report notification sent to ${adminsSnapshot.size} admins`);

      return null;
    } catch (error) {
      console.error('Error sending report notification:', error);
      return null;
    }
  });

/**
 * Trigger: When a report status is updated
 * Action: Send notification to the reporter
 */
exports.onReportStatusUpdate = functions.firestore
  .document('reports/{reportId}')
  .onUpdate(async (change, context) => {
    try {
      const before = change.before.data();
      const after = change.after.data();
      const reportId = context.params.reportId;

      // Check if status changed
      if (before.status === after.status) {
        return null;
      }

      const reporterId = after.userId;
      if (!reporterId) {
        return null;
      }

      // Get reporter's FCM token
      const reporterDoc = await db.collection('users').doc(reporterId).get();
      if (!reporterDoc.exists) {
        return null;
      }

      const reporter = reporterDoc.data();
      const fcmToken = reporter.fcmToken;

      if (!fcmToken) {
        return null;
      }

      // Determine status message
      let statusMessage = '';
      switch (after.status) {
        case 'reviewed':
          statusMessage = 'Báo cáo của bạn đang được xem xét';
          break;
        case 'resolved':
          statusMessage = 'Báo cáo của bạn đã được xử lý';
          break;
        case 'rejected':
          statusMessage = 'Báo cáo của bạn đã bị từ chối';
          break;
        case 'dismissed':
          statusMessage = 'Báo cáo của bạn đã được bỏ qua';
          break;
        default:
          return null;
      }

      // Send notification
      const message = {
        token: fcmToken,
        notification: {
          title: '📋 Cập nhật báo cáo',
          body: statusMessage,
        },
        data: {
          type: 'report_resolved',
          reportId: reportId,
        },
        android: {
          priority: 'normal',
          notification: {
            channelId: 'reports_channel',
            icon: '@mipmap/ic_launcher',
          },
        },
      };

      await messaging.send(message);

      // Save notification to Firestore
      await db.collection('notifications').add({
        userId: reporterId,
        type: 'report_resolved',
        title: '📋 Cập nhật báo cáo',
        body: statusMessage,
        reportId: reportId,
        isRead: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      console.log(`Report status notification sent to ${reporterId}`);
      return null;
    } catch (error) {
      console.error('Error sending report status notification:', error);
      return null;
    }
  });

/**
 * Trigger: When a new user is created
 * Action: Send welcome notification
 */
exports.onNewUser = functions.firestore
  .document('users/{userId}')
  .onCreate(async (snapshot, context) => {
    try {
      const user = snapshot.data();
      const userId = context.params.userId;

      if (!user || !user.fcmToken) {
        console.log('No FCM token for new user');
        return null;
      }

      // Send welcome notification
      const message = {
        token: user.fcmToken,
        notification: {
          title: `🎉 Chào mừng ${user.name || 'bạn'}!`,
          body: 'Khám phá các quán cà phê và nhà hàng tuyệt vời xung quanh bạn',
        },
        data: {
          type: 'welcome_message',
        },
        android: {
          priority: 'normal',
          notification: {
            channelId: 'system_channel',
            icon: '@mipmap/ic_launcher',
          },
        },
      };

      await messaging.send(message);

      // Save notification to Firestore
      await db.collection('notifications').add({
        userId: userId,
        type: 'welcome_message',
        title: `🎉 Chào mừng ${user.name || 'bạn'}!`,
        body: 'Khám phá các quán cà phê và nhà hàng tuyệt vời xung quanh bạn',
        isRead: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      console.log(`Welcome notification sent to ${userId}`);
      return null;
    } catch (error) {
      console.error('Error sending welcome notification:', error);
      return null;
    }
  });

/**
 * HTTP Function: Send system announcement to all users
 * Usage: Call with POST { title, body }
 */
exports.sendSystemAnnouncement = functions.https.onCall(async (data, context) => {
  // Check if caller is admin
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const callerDoc = await db.collection('users').doc(context.auth.uid).get();
  if (!callerDoc.exists || callerDoc.data().role !== 'admin') {
    throw new functions.https.HttpsError('permission-denied', 'Only admins can send announcements');
  }

  const { title, body } = data;
  if (!title || !body) {
    throw new functions.https.HttpsError('invalid-argument', 'Title and body are required');
  }

  try {
    // Get all users with FCM tokens
    const usersSnapshot = await db.collection('users')
      .where('fcmToken', '!=', null)
      .get();

    const notifications = [];
    for (const userDoc of usersSnapshot.docs) {
      const user = userDoc.data();
      
      if (user.fcmToken) {
        // Send push notification
        const message = {
          token: user.fcmToken,
          notification: {
            title: `📢 ${title}`,
            body: body,
          },
          data: {
            type: 'system_announcement',
          },
          android: {
            priority: 'normal',
            notification: {
              channelId: 'system_channel',
              icon: '@mipmap/ic_launcher',
            },
          },
        };

        notifications.push(
          messaging.send(message).catch(err => console.log(`Failed to send to ${userDoc.id}:`, err))
        );

        // Save notification to Firestore
        notifications.push(db.collection('notifications').add({
          userId: userDoc.id,
          type: 'system_announcement',
          title: `📢 ${title}`,
          body: body,
          isRead: false,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        }));
      }
    }

    await Promise.all(notifications);
    console.log(`System announcement sent to ${usersSnapshot.size} users`);

    return { success: true, userCount: usersSnapshot.size };
  } catch (error) {
    console.error('Error sending system announcement:', error);
    throw new functions.https.HttpsError('internal', 'Failed to send announcement');
  }
});

/**
 * Scheduled Function: Clean up old notifications (older than 30 days)
 * Runs daily at midnight
 */
exports.cleanupOldNotifications = functions.pubsub
  .schedule('0 0 * * *')
  .timeZone('Asia/Ho_Chi_Minh')
  .onRun(async (context) => {
    try {
      const thirtyDaysAgo = new Date();
      thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

      const oldNotifications = await db.collection('notifications')
        .where('createdAt', '<', thirtyDaysAgo)
        .where('isRead', '==', true)
        .limit(500)
        .get();

      if (oldNotifications.empty) {
        console.log('No old notifications to clean up');
        return null;
      }

      const batch = db.batch();
      oldNotifications.docs.forEach(doc => {
        batch.delete(doc.ref);
      });

      await batch.commit();
      console.log(`Cleaned up ${oldNotifications.size} old notifications`);

      return null;
    } catch (error) {
      console.error('Error cleaning up notifications:', error);
      return null;
    }
  });
