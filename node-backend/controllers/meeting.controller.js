// controllers/meeting.controller.js
const meetingServices = require("../services/meeting.service");

exports.startMeeting = (req, res, next) => {
    const { hostId, hostName } = req.body;

    var model = {
        hostId: hostId,
        hostName: hostName,
        startTime: new Date()
    };
    
    meetingServices.startMeeting(model, (error, result) => {
        if (error) {
            return next(error);
        }
        return res.status(200).send({
            message: "Success",
            data: result,
        });
    });
}

exports.checkMeetingExists = (req, res, next) => {
    const { meetingId } = req.query;

    meetingServices.checkMeetingExists(meetingId, (error, results) => {
        if (error) {
            return res.status(404).send({
                message: "Meeting not found",
                error: error
            });
        }
        return res.status(200).send({
            message: "Success",
            data: results
        });
    });
}

exports.getAllMeetingUsers = (req, res, next) => {
    const { meetingId } = req.query;

    meetingServices.getAllMeetingUsers(meetingId, (error, results) => {
        if (error) {
            return next(error);
        }
        return res.status(200).send({
            message: "Success",
            data: results
        });
    });
}