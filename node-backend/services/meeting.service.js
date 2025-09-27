// services/meeting.service.js
const { meeting } = require("../models/meeting.model");
const { meetingUser } = require("../models/meeting-user.model");

async function getAllMeetingUsers(meetingId, callback) {
    meetingUser.find({ meetingId: meetingId })
        .then((response) => {
            return callback(null, response);
        }).catch((error) => {
            return callback(error);
        });
}

async function startMeeting(params, callback) {
    const meetingSchema = new meeting(params);
    meetingSchema
        .save()
        .then((response) => {
            return callback(null, response);
        })
        .catch((error) => {
            return callback(error);
        });
}

async function joinMeeting(params, callback) {
    const meetingUserModel = new meetingUser(params);

    meetingUserModel
        .save()
        .then(async (response) => {
            await meeting.findByIdAndUpdate(
                params.meetingId, 
                { $addToSet: { "meetingUsers": response._id } }
            );
            return callback(null, response);
        })
        .catch((error) => {
            return callback(error);
        });
}

async function checkMeetingExists(meetingId, callback) {
    meeting.findById(meetingId, "hostId hostName startTime")
        .populate("meetingUsers", "userId name")
        .then((response) => {
            if (!response) {
                callback("Invalid Meeting ID", null);
            } else {
                callback(null, response);
            }
        })
        .catch((error) => {
            return callback(error, null);
        });
}

async function getMeetingUser(params, callback) {
    const { meetingId, userId } = params;

    meetingUser.findOne({ meetingId, userId })
        .then((response) => {
            return callback(null, response);
        })
        .catch((error) => {
            return callback(error);
        });
}

async function updateMeetingUser(params, callback) {
    meetingUser.updateOne(
        { userId: params.userId }, 
        { $set: params }, 
        { new: true }
    )
        .then((response) => {
            return callback(null, response);
        })
        .catch((error) => {
            return callback(error);
        });
}

async function getUserBySocketId(params, callback) {
    const { meetingId, socketId } = params;

    meetingUser
        .findOne({ meetingId, socketId })
        .then((response) => {
            return callback(null, response);
        })
        .catch((error) => {
            return callback(error);
        });
}

async function isMeetingPresent(meetingId, callback) {
    meeting.findById(meetingId)
        .then((response) => {
            if (!response) {
                callback("Invalid Meeting ID", false);
            } else {
                callback(null, true);
            }
        })
        .catch((error) => {
            return callback(error, false);
        });
}

module.exports = {
    startMeeting,
    joinMeeting,
    getAllMeetingUsers,
    isMeetingPresent,
    checkMeetingExists,
    getUserBySocketId,
    updateMeetingUser,
    getMeetingUser,
};