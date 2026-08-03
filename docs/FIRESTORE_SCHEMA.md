# Firestore Collections Schema

All documents should include `schoolId` (multi-tenant) and timestamps where noted.

## users
| Field | Type | Notes |
|-------|------|-------|
| email | string | |
| phone | string? | |
| displayName | string | |
| role | string | admin, principal, teacher, student, parent, accountant, librarian, transportManager |
| schoolId | string | |
| photoUrl | string? | |
| isActive | bool | |
| createdAt | timestamp | |
| lastLoginAt | timestamp? | |
| metadata | map | |

## students
| Field | Type |
|-------|------|
| userId | string |
| schoolId | string |
| admissionNumber | string |
| firstName, lastName | string |
| classId, sectionId | string |
| rollNumber | string |
| dateOfBirth | timestamp |
| gender | string |
| bloodGroup | string? |
| address | string? |
| parentIds | string[] |
| photoUrl | string? |
| isActive | bool |
| createdAt | timestamp |

## attendance
| Field | Type |
|-------|------|
| schoolId | string |
| studentId | string |
| classId, sectionId | string |
| date | timestamp |
| status | string | present, absent, late, halfDay, excused |
| markedBy | string |
| remarks | string? |

## fees
| Field | Type |
|-------|------|
| schoolId | string |
| studentId | string |
| title | string |
| amount | number |
| paidAmount | number |
| dueDate | timestamp |
| status | string | pending, partial, paid, overdue, waived |
| academicYear | string |

## homework
| Field | Type |
|-------|------|
| schoolId | string |
| classId, sectionId | string |
| subject | string |
| title, description | string |
| teacherId | string |
| dueDate | timestamp |
| attachmentUrls | string[] |
| createdAt | timestamp |

## notices
| Field | Type |
|-------|------|
| schoolId | string |
| title, body | string |
| priority | string | low, normal, high, urgent |
| targetRoles | string[] |
| createdBy | string |
| createdAt | timestamp |
| expiresAt | timestamp? |

## payments
| Field | Type |
|-------|------|
| schoolId | string |
| feeId, studentId | string |
| amount | number |
| method | string | upi, card, cash, razorpay, stripe |
| transactionId | string? |
| status | string |
| paidAt | timestamp |

Additional collections (`teachers`, `parents`, `exams`, `results`, `buses`, `routes`, `library_books`, `issued_books`, `leaves`, `payroll`, `chat_rooms`, `messages`, `notifications`, `certificates`, `settings`, `audit_logs`) follow the same multi-tenant `schoolId` pattern.
