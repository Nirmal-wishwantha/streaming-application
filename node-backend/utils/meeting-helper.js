// utils/meeting-helper.js
const meetingServices = require("../services/meeting.service");
const { meetingPayloadEnum } = require("../utils/meeting-payload.enum");

async function joinMeeting(meetingId, socket, meetingServer, payload) {
    const { userId, name } = payload.data;

    meetingServices.isMeetingPresent(meetingId, async (error, result) => {
        if (error && !result) {
            sendMessage(socket, {
                type: meetingPayloadEnum.NOT_FOUND
            });
            return;
        }
        
        if (result) {
            addUser(socket, { meetingId, userId, name })
                .then((result) => {
                    if (result) {
                        sendMessage(socket, {
                            type: meetingPayloadEnum.JOINED_MEETING, 
                            data: { userId }
                        });

                        broadcastUsers(meetingId, socket, meetingServer, {
                            type: meetingPayloadEnum.USER_JOINED,
                            data: {
                                userId,
                                name,
                                ...payload.data
                            }
                        });
                    }
                })
                .catch((error) => {
                    console.log(error);
                });
        }
    });
}

function forwardConnectionRequest(meetingId, socket, meetingServer, payload) {
    const { userId, otherUserId, name } = payload.data;

    var model = {
        meetingId: meetingId,
        userId: otherUserId
    };

    meetingServices.getMeetingUser(model, (error, result) => {
        if (result) {
            var sendPayload = JSON.stringify({
                type: meetingPayloadEnum.CONNECTION_REQUEST,
                data: {
                    userId,
                    name,
                    ...payload.data
                }
            });

            meetingServer.to(result.socketId).emit('message', sendPayload);
        }
    });
}

function forwardIceCandidate(meetingId, socket, meetingServer, payload) {
    const { userId, otherUserId, candidate } = payload.data;

    var model = {
        meetingId: meetingId,
        userId: otherUserId
    };

    meetingServices.getMeetingUser(model, (error, result) => {
        if (result) {
            var sendPayload = JSON.stringify({
                type: meetingPayloadEnum.ICECANDIDATE,
                data: {
                    userId,
                    candidate,
                    ...payload.data
                }
            });

            meetingServer.to(result.socketId).emit('message', sendPayload);
        }
    });
}

function forwardOfferSDP(meetingId, socket, meetingServer, payload) {
    const { userId, otherUserId, sdp } = payload.data;

    var model = {
        meetingId: meetingId,
        userId: otherUserId
    };

    meetingServices.getMeetingUser(model, (error, result) => {
        if (result) {
            var sendPayload = JSON.stringify({
                type: meetingPayloadEnum.OFFER_SDP,
                data: {
                    userId,
                    sdp,
                    ...payload.data
                }
            });

            meetingServer.to(result.socketId).emit('message', sendPayload);
        }
    });
}

function forwardAnswerSDP(meetingId, socket, meetingServer, payload) {
    const { userId, otherUserId, sdp } = payload.data;

    var model = {
        meetingId: meetingId,
        userId: otherUserId
    };

    meetingServices.getMeetingUser(model, (error, result) => {
        if (result) {
            var sendPayload = JSON.stringify({
                type: meetingPayloadEnum.ANSWER_SDP,
                data: {
                    userId,
                    sdp,
                    ...payload.data
                }
            });

            meetingServer.to(result.socketId).emit('message', sendPayload);
        }
    });
}

function endMeeting(meetingId, socket, meetingServer, payload) {
    const { userId } = payload.data;

    broadcastUsers(meetingId, socket, meetingServer, {
        type: meetingPayloadEnum.MEETING_ENDED,
        data: { userId: userId }
    });

    meetingServices.getAllMeetingUsers(meetingId, (error, result) => {
        if (result) {
            for (let i = 0; i < result.length; i++) {
                const meetingUser = result[i];
                const socketId = meetingUser.socketId;
                if (meetingServer.sockets.sockets.get(socketId)) {
                    meetingServer.sockets.sockets.get(socketId).disconnect();
                }
            }
        }
    });
}

function forwardEvent(meetingId, socket, meetingServer, payload) {
    const { userId } = payload.data;

    broadcastUsers(meetingId, socket, meetingServer, {
        type: payload.type,
        data: {
            userId: userId,
            ...payload.data,
        }
    });
}

function userLeft(meetingId, socket, meetingServer, payload) {
    const { userId } = payload.data;

    broadcastUsers(meetingId, socket, meetingServer, {
        type: meetingPayloadEnum.USER_LEFT,
        data: { userId: userId }
    });
}

function addUser(socket, { meetingId, userId, name }) {
    return new Promise(function (resolve, reject) {
        meetingServices.getMeetingUser({ meetingId, userId }, (error, results) => {
            if (!results) {
                var model = {
                    socketId: socket.id,
                    meetingId: meetingId,
                    userId: userId,
                    joined: true,
                    name: name,
                    isAlive: true
                };

                meetingServices.joinMeeting(model, (error, results) => {
                    if (results) {
                        resolve(true);
                    }
                    if (error) {
                        reject(error);
                    }
                });
            } else {
                meetingServices.updateMeetingUser({
                    userId: userId,
                    socketId: socket.id,
                }, (error, results) => {
                    if (results) {
                        resolve(true);
                    }
                    if (error) {
                        reject(error);
                    }
                });
            }
        });
    });
}

function sendMessage(socket, payload) {
    socket.emit('message', JSON.stringify(payload));
}

function broadcastUsers(meetingId, socket, meetingServer, payload) {
    socket.broadcast.emit('message', JSON.stringify(payload));
}

module.exports = {
    joinMeeting,
    forwardConnectionRequest,
    forwardIceCandidate,
    forwardOfferSDP,
    forwardAnswerSDP,
    userLeft,
    endMeeting,
    forwardEvent
};
