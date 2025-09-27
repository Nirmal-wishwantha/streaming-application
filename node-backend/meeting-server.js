// meeting-server.js (Fixed)
const meetingHelper = require("./utils/meeting-helper");
const { meetingPayloadEnum } = require("./utils/meeting-payload.enum");

function parseMessage(message) {
    try {
        const payload = JSON.parse(message);
        return payload;
    } catch (error) {
        return { type: meetingPayloadEnum.UNKNOWN };
    }
}

function listenMessage(meetingId, socket, meetingServer) {
    socket.on('message', (message) => handleMessage(meetingId, socket, message, meetingServer)); // Fixed: pass message parameter
}

function handleMessage(meetingId, socket, message, meetingServer) { // Fixed: parameter order (message before meetingServer)
    var payload = "";

    if (typeof message === 'string') {
        payload = parseMessage(message);
    } else {
        payload = message;
    }

    switch (payload.type) {
        case meetingPayloadEnum.JOIN_MEETING:
            meetingHelper.joinMeeting(meetingId, socket, meetingServer, payload);
            break;
        case meetingPayloadEnum.CONNECTION_REQUEST:
            meetingHelper.forwardConnectionRequest(meetingId, socket, meetingServer, payload);
            break;
        case meetingPayloadEnum.OFFER_SDP:
            meetingHelper.forwardOfferSDP(meetingId, socket, meetingServer, payload);
            break;
        case meetingPayloadEnum.ICECANDIDATE:
            meetingHelper.forwardIceCandidate(meetingId, socket, meetingServer, payload);
            break;
        case meetingPayloadEnum.ANSWER_SDP: // Fixed: ANSER_SDP -> ANSWER_SDP
            meetingHelper.forwardAnswerSDP(meetingId, socket, meetingServer, payload); // Fixed: forwardAnserSDP -> forwardAnswerSDP (assuming helper method matches)
            break;
        case meetingPayloadEnum.LEAVE_MEETING:
            meetingHelper.userLeft(meetingId, socket, meetingServer, payload);
            break;
        case meetingPayloadEnum.END_MEETING:
            meetingHelper.endMeeting(meetingId, socket, meetingServer, payload);
            break;

        case meetingPayloadEnum.VIDEO_TOGGLE:
        case meetingPayloadEnum.AUDIO_TOGGLE:
            meetingHelper.forwardEvent(meetingId, socket, meetingServer, payload);
            break;

        case meetingPayloadEnum.UNKNOWN:
            break;

        default:
            break;
    }
}

function initMeetingServer(server) { // Fixed: consistent naming
    const io = require("socket.io")(server); // Fixed: renamed to io to avoid confusion with parameter

    io.on('connection', socket => { // Fixed: use io instead of meetingServer
        const meetingId = socket.handshake.query.id;

        listenMessage(meetingId, socket, io); // Fixed: pass io as meetingServer
    });
}

module.exports = {
    initMeetingServer
};