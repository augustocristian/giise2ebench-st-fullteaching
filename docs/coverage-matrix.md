# Coverage matrix

Which test case covers which requirement (the columns are the requirements of [`userrequirements_en.md`](userrequirements_en.md), sub-requirements included). ● = the case checks the requirement. The cases are the test classes of the Selenium + Java suite; the other suites cover the same scenarios.

Requirements: **1** Enrolled courses, **2** Course access (classes by date), **3** Create courses, **4.1** Class title, **4.2** Class description, **4.3** Class date and time, **4.4** Invited students, **4.5** Class files, **4.6** Class forum, **5.1** Student dashboard information, **5.2** Forum comments, **5.3** Download files, **6.1** Start class, **6.2** Teacher audio, **6.3** Teacher webcam, **6.4** Class information (teacher), **6.5** Chat (teacher), **6.6** Pass turn, **6.7** Revoke turn, **6.8** End class, **7.1** Enter class, **7.2** Receive teacher feed, **7.3** Mute teacher feed, **7.4** Class information (student), **7.5** Chat (student), **7.6** Ask for turn, **7.7** Cancel turn, **7.8** Share audio and webcam, **8** Register, **9** Log in, **10** Edit course, **11** Edit class, **12** Edit profile, **13** Course description, **14** CAPTCHA, **15** Calendar, **16.1** Add student by email, **16.2** Add several emails, **16.3** Add from file.

| Case | Title | 1 | 2 | 3 | 4.1 | 4.2 | 4.3 | 4.4 | 4.5 | 4.6 | 5.1 | 5.2 | 5.3 | 6.1 | 6.2 | 6.3 | 6.4 | 6.5 | 6.6 | 6.7 | 6.8 | 7.1 | 7.2 | 7.3 | 7.4 | 7.5 | 7.6 | 7.7 | 7.8 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16.1 | 16.2 | 16.3 |
|---|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| TC01 | loginTest |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC02 | spiderLoggedTest | ● | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC03 | spiderUnLoggedTest |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| TC04 | studentCourseMainTest | ● | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  | ● |  |  |  |
| TC05 | teacherCourseMainTest | ● | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  | ● |  |  |  |
| TC06 | teacherCreateAndDeleteCourseTest | ● | ● | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● | ● |  |  |  |  |  |  |  |  |
| TC07 | teacherEditCourseValues | ● | ● | ● |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● | ● |  |  | ● |  |  |  |  |  |
| TC08 | teacherDeleteCourseTest | ● | ● | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC09 | forumLoadEntriesTest | ● | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC10 | forumNewEntryTest | ● | ● |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC11 | forumNewCommentTest | ● | ● |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC12 | forumNewReply2CommentTest | ● | ● |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC13 | courseRestOperations | ● | ● | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● | ● |  |  |  |  |  |  |  |  |
| TC14 | courseInfoRestOperations | ● | ● | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● | ● |  |  | ● |  |  |  |  |  |
| TC15 | sessionRestOperations | ● | ● | ● | ● | ● | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC16 | forumRestOperations | ● | ● | ● |  |  |  |  |  | ● | ● | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC17 | filesRestOperations | ● | ● | ● |  |  |  |  | ● |  |  |  | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC18 | attendersRestOperations | ● | ● | ● |  |  |  | ● |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | ● |  |  |  |  |  |  | ● |  |  |
| TC19 | sessionTest | ● | ● |  |  |  |  |  |  |  |  |  |  | ● |  |  | ● |  |  |  |  | ● |  |  | ● |  |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |
| TC20 | oneToOneVideoAudioSessionChrome | ● | ● |  | ● | ● | ● |  |  |  |  |  |  | ● | ● | ● | ● |  | ● | ● | ● | ● | ● |  | ● |  | ● |  | ● |  | ● |  |  |  |  |  |  |  |  |  |
| TC21 | oneToOneChatInSessionChrome | ● | ● |  |  |  |  |  |  |  |  |  |  | ● |  |  | ● | ● |  |  | ● | ● |  |  | ● | ● |  |  |  |  | ● |  |  |  |  |  |  |  |  |  |

Requirements without any case: 7.3, 7.7, 8, 11, 12, 14, 16.2, 16.3.
