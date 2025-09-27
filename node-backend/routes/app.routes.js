// routes/app.routes.js
const meetingController = require("../controllers/meeting.controller.js");
const express = require("express");
const router = express.Router();

router.post("/meeting/start", meetingController.startMeeting);
router.get("/meeting/join", meetingController.checkMeetingExists);
router.get("/meeting/get-users", meetingController.getAllMeetingUsers);

module.exports = router;