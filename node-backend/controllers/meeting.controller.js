const meetingServices = require("../services/meeting.service");

exports.startMeeting = (req, res, next) => {
    const { hostId, hostname } = req.body;

    var model = {
        hostId: hostId,
        hostname: hostname,
        startTime: Date.now()
    };
    meetingServices.startMeeting(model, (error, result) => {
        if (error) {
            return next(error);
        }
        return res.status(200).send({
            message: "Success",
            data: result.id,
        });
    })
}

exports.checkMeetingExists = (req, res, next) => {
    const { meetingId } = req.query;

    meetingServices.checkMeetingExists(meetingId, (error, results) => {
        if (error) {
            return next(error);
        }
        return res.status(200).send({
            message: "Success",
            data: results
        })
    })
}


exports.getAllMeetingUsers= (req, res, next) => {
     const { meetingId } = req.query;

    meetingServices.checkMeetingExists(meetingId, (error, results) => {
        if (error) {
            return next(error);
        }
        return res.status(200).send({
            message: "Success",
            data: results
        })
    })
}
