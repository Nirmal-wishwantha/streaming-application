// meeting-server.js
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
    socket.on('message', (message) => {
        handleMessage(meetingId, socket, message, meetingServer);
    });
    
    socket.on('disconnect', () => {
        console.log(`User disconnected from meeting ${meetingId}`);
        // Handle user disconnect cleanup here if needed
    });
}

function handleMessage(meetingId, socket, message, meetingServer) {
    let payload;

    if (typeof message === 'string') {
        payload = parseMessage(message);
    } else {
        payload = message;
    }

    console.log(`Handling message type: ${payload.type} for meeting: ${meetingId}`);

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
        case meetingPayloadEnum.ANSWER_SDP:
            meetingHelper.forwardAnswerSDP(meetingId, socket, meetingServer, payload);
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
            console.log('Unknown message type received');
            break;
        default:
            console.log(`Unhandled message type: ${payload.type}`);
            break;
    }
}

function initMeetingServer(server) {
    const io = require("socket.io")(server, {
        cors: {
            origin: "*",
            methods: ["GET", "POST"]
        }
    });

    io.on('connection', socket => {
        const meetingId = socket.handshake.query.id;
        console.log(`New connection for meeting: ${meetingId}, socket: ${socket.id}`);
        
        if (!meetingId) {
            console.log('No meeting ID provided, disconnecting socket');
            socket.disconnect();
            return;
        }

        listenMessage(meetingId, socket, io);
    });

    return io;
}

module.exports = {
    initMeetingServer
};