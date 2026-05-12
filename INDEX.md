Welcome to Spring OAuth2 Demo Application!
=============================================

This file serves as your starting point. Read this first!

📖 DOCUMENTATION GUIDE
======================

Choose where to start based on your needs:

1. 🎯 "I want to use this NOW" (5 min read)
   → Start with: SETUP_COMPLETE.md

2. 📚 "I want to understand OAuth2" (20 min read)
   → Start with: README.md

3. 🔧 "I want to use the API" (30 min read)
   → Start with: USAGE_GUIDE.md

4. 🎓 "I want full details" (60 min read)
   → Start with: PROJECT_GUIDE.md


🚀 QUICK START (30 seconds)
===========================

Step 1: Build
  .\gradlew clean build

Step 2: Run
  .\gradlew bootRun

Step 3: Test
  curl -k https://localhost:8443/oauth/health


📂 FILE STRUCTURE
=================

Documentation/
  ├── THIS FILE (START HERE)
  ├── SETUP_COMPLETE.md          ← Setup guide & quick start
  ├── README.md                  ← Technical overview
  ├── USAGE_GUIDE.md             ← API reference
  └── PROJECT_GUIDE.md           ← Full documentation

Code/
  ├── src/main/java/
  │   └── com/automation/
  │       ├── OAuth2DemoApplication.java
  │       ├── config/
  │       │   ├── AuthorizationServerConfig.java
  │       │   ├── SecurityConfig.java
  │       │   └── OAuth2ClientConfigExample.java
  │       └── controller/
  │           ├── OAuth2Controller.java
  │           └── WelcomeController.java
  ├── src/main/resources/
  │   └── application.properties
  └── src/test/java/
      └── com/automation/controller/
          └── OAuth2ControllerTest.java

Testing/
  ├── test-oauth2.ps1              ← PowerShell test script
  ├── test-oauth2.sh               ← Bash test script
  └── postman-collection.json      ← Postman requests

Build Helpers/
  ├── build.ps1                    ← PowerShell build script
  ├── build.bat                    ← Windows batch script
  ├── build.gradle                 ← Gradle configuration
  ├── gradlew                       ← Gradle wrapper (Linux/Mac)
  └── gradlew.bat                  ← Gradle wrapper (Windows)


🎯 WHAT IS THIS?
================

A complete OAuth2 Authorization Server implementation featuring:
  ✓ OAuth2 Authorization Code Grant Flow
  ✓ Token Management (generate, refresh, introspect, revoke)
  ✓ Basic Authentication
  ✓ Spring Security integration
  ✓ REST API with 6 endpoints
  ✓ Complete documentation
  ✓ Test scripts
  ✓ Postman collection


🔑 CREDENTIALS
==============

Client ID:     demo-client-id
Client Secret: demo-client-secret

Test Users:
  user / password
  admin / admin123


🌐 ENDPOINTS
============

/oauth/health              - Server health check
/oauth/authorize           - Get authorization code
/oauth/token               - Exchange code for tokens
/oauth/token/refresh       - Refresh expired token
/oauth/token/introspect    - Check token validity
/oauth/token/revoke        - Revoke token


🛠️ BUILD COMMANDS
=================

Using PowerShell Helper:
  .\build.ps1 -Command build    # Build only
  .\build.ps1 -Command run      # Run server
  .\build.ps1 -Command test     # Run tests
  .\build.ps1 -Command all      # Build + run

Using Gradle Directly:
  .\gradlew clean build         # Build
  .\gradlew bootRun             # Run
  .\gradlew test                # Test


🧪 TESTING
==========

Option 1 - PowerShell Test Script:
  .\test-oauth2.ps1
  (Runs all tests automatically)

Option 2 - Postman Collection:
  1. Open Postman
  2. Import: postman-collection.json
  3. Set variables
  4. Run requests

Option 3 - Manual cURL:
  curl -k https://localhost:8443/oauth/health


📖 READING ORDER
================

Recommended reading order based on your knowledge level:

BEGINNER:
  1. This file (INDEX.md)
  2. SETUP_COMPLETE.md (setup instructions)
  3. USAGE_GUIDE.md (how to use the API)

INTERMEDIATE:
  1. README.md (technical overview)
  2. USAGE_GUIDE.md (API details)
  3. Source code in src/main/java/

ADVANCED:
  1. PROJECT_GUIDE.md (full documentation)
  2. Source code (all files)
  3. Tests in src/test/java/


⚡ KEY FACTS
============

✓ Server: https://localhost:8443 (HTTPS with self-signed cert)
✓ Language: Java 17+
✓ Framework: Spring Boot 3.0.0
✓ Security: Spring Security 6.0.0
✓ Demo: In-memory storage (no database needed)
✓ Token Life: 1 hour access, refresh tokens included
✓ Auth Code Life: 10 minutes
✓ Tests: 8 unit tests included
✓ Documentation: 4 complete guides
✓ Testing Tools: PowerShell, Bash, Postman


⚠️ IMPORTANT NOTES
==================

1. SELF-SIGNED CERTIFICATE
   - Uses self-signed SSL for demo
   - Use -k with curl or -SkipCertificateCheck with PowerShell

2. IN-MEMORY STORAGE
   - Tokens stored in memory (not persistent)
   - Restart clears all data

3. DEMO APPLICATION
   - Not production-ready as-is
   - For production: add database, real certificates, security headers
   - See PROJECT_GUIDE.md for production checklist

4. REQUIREMENTS
   - Java 17+ (check with: java -version)
   - Gradle (included via gradlew)
   - Windows PowerShell or bash


❓ FREQUENTLY ASKED QUESTIONS
=============================

Q: How do I start?
A: Run ".\gradlew bootRun" and read SETUP_COMPLETE.md

Q: What is OAuth2?
A: An authentication/authorization protocol. See README.md

Q: How do I test the API?
A: Run ".\test-oauth2.ps1" or use postman-collection.json

Q: Can I use this in production?
A: Not as-is. Review PROJECT_GUIDE.md for production setup.

Q: How do I change the port?
A: Edit src/main/resources/application.properties

Q: Where are the tokens stored?
A: In memory (Java HashMap). Add database for production.

Q: Can I modify the code?
A: Yes! See customization section in PROJECT_GUIDE.md

Q: What if port 8443 is in use?
A: Change port in application.properties or kill the process


🚀 GETTING STARTED NOW
=======================

Copy & paste these commands:

# 1. Build
.\gradlew clean build

# 2. Run (in terminal 1)
.\gradlew bootRun

# 3. Test (in terminal 2)
.\test-oauth2.ps1

# OR test manually
curl -k https://localhost:8443/oauth/health


📞 WHERE TO FIND HELP
====================

Problem?                          Solution?
Port already in use              Edit application.properties or restart
SSL certificate warning          Normal for self-signed, use -k flag
Java not found                   Install Java 17+ from oracle.com
Build fails                      Try: .\gradlew clean build
Need API details                 Read USAGE_GUIDE.md
Need configuration help          Read PROJECT_GUIDE.md
Want example requests            See postman-collection.json


🎓 LEARNING PATH
================

1. Read this file (you are here)
2. Read SETUP_COMPLETE.md (5 min)
3. Run .\gradlew bootRun (2 min)
4. Run .\test-oauth2.ps1 (5 min)
5. Read README.md (20 min)
6. Read USAGE_GUIDE.md (30 min)
7. Try Postman collection (30 min)
8. Review PROJECT_GUIDE.md (60 min)
9. Review source code (varies)
10. Customize for your needs


🎉 NEXT STEP
============

👉 Read SETUP_COMPLETE.md

Or immediately start with:
   .\gradlew bootRun


Questions? Check the documentation files listed above.

Good luck! 🚀

