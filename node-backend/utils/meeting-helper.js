const { Promise } = require("mongoose");
const meetingServices = require("../services/meeting.service");
const { MeetingPayloadEnum, meetingPayloadEnum } = require("../utils/meeting-payload.enum");

async function joinMeeting(meetingId, socket, meetingServer, payload) {

    const { userId, name } = payload.data;

    meetingServer.isMeetingPresent(meetingId, async (error, result) => {

        if (error && !result) {
            sendMessage(socket, {
                type: meetingPayloadEnum.NOT_FOUND
            });
        }
        if (result) {
            addUser(socket, { meetingId, userId, name }).then((result) => {
                if (result) {
                    sendMessage(socket, {
                        type: meetingPayloadEnum.JOINED_MEETING, data: {
                            userId
                        }
                    });

                    //not
                    broadcastUser(meetingId, socket, meetingServer, {
                        type: meetingPayloadEnum.USER_JOINED,
                        data: {
                            userId,
                            name,
                            ...payload.data
                        }
                    });

                }
            }, (error) => {
                console.log(error);
            });
        }
    });
}


function forwardConnectionRequest(meetingId, socket, meetingServer, payload) {
    const { userId, otherUserid, name } = payload.data;

    var model = {
        meetingId: meetingId,
        userId: otherUserid
    };

    meetingServices.getAllMeetingUsers(model, (error, result) => {
        if (result) {
            var sendPayload = JSON.stringify({
                type: meetingPayloadEnum.CONNECTION_REQUEST,
                data: {
                    userId,
                    name,
                    ...payload.data
                }
            })

            meetingServer.to(result.socketId).emit('massage', sendPayload)
        }
    })
}




function forwardIceCandidate(meetingId, socket, meetingServer, payload) {
    const { userId, otherUserid, candidate } = payload.data;

    var model = {
        meetingId: meetingId,
        userId: otherUserid
    };

    meetingServices.getAllMeetingUsers(model, (error, result) => {
        if (result) {
            var sendPayload = JSON.stringify({
                type: meetingPayloadEnum.ICECANDIDATE,
                data: {
                    userId,
                    candidate,
                    ...payload.data
                }
            })

            meetingServer.to(result.socketId).emit('massage', sendPayload)
        }
    })
}



function forwardOfferSDP(meetingId, socket, meetingServer, payload) {
    const { userId, otherUserid, sdp } = payload.data;

    var model = {
        meetingId: meetingId,
        userId: otherUserid
    };

    meetingServices.getAllMeetingUsers(model, (error, result) => {
        if (result) {
            var sendPayload = JSON.stringify({
                type: meetingPayloadEnum.OFFER_SDP,
                data: {
                    userId,
                    sdp,
                    ...payload.data
                }
            })

            meetingServer.to(result.socketId).emit('massage', sendPayload)
        }
    })
}




function forwardAnserSDP(meetingId, socket, meetingServer, payload) {
    const { userId, otherUserid, sdp } = payload.data;

    var model = {
        meetingId: meetingId,
        userId: otherUserid
    };

    meetingServices.getAllMeetingUsers(model, (error, result) => {
        if (result) {
            var sendPayload = JSON.stringify({
                type: meetingPayloadEnum.ANSER_SDP,
                data: {
                    userId,
                    sdp,
                    ...payload.data
                }
            })

            meetingServer.to(result.socketId).emit('massage', sendPayload)
        }
    })
}



function endMeeting(meetingId, socket, meetingServer, payload) {
    const { userId } = payload.data;

    broadcastUser.apply(meetingId, socket, meetingServer, {
        type: MeetingPayloadEnum.MEETING_ENDED,
        data: {
            userId: userId
        }
    });

    meetingServices.getAllMeetingUsers(meetingId, (error, result) => {
        for (let i = 0; i < result.length; i++) {
            const meetingUser = result[i];
            meetingServer.sockets.connected[meetingUser.socketId].disconnect();
        }

    })
}




function forwardEvent(meetingId, socket, meetingServer, payload) {
    const { userId } = payload.data;

    broadcastUser.apply(meetingId, socket, meetingServer, {
        type: payload.type,
        data: {
            userId: userId,
            ...payload.data,
        }
    });

}















function userLeft(meetingId, socket, meetingServer, payload) {
    const { userId } = payload.data;

    broadcastUser.apply(meetingId, socket, meetingServer, {

        type: MeetingPayloadEnum.USER_LEFT,
        data: {
            userId: userId
        }
    });
}










function addUser(socket, { meetingId, userId, name }) {

    let Promise = new Promise(function (resolve, reject) {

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
            }
            else {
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

    return Promise;
}


function sendMessage(socket, payload) {
    socket.send(JSON.stringify(payload));
}

function broadcastUser(meetId, socket, meetingServer, payload) {
    socket.broadcast.email("massage", JSON.stringify(payload));
}




module.exports = {
    joinMeeting,
    forwardConnectionRequest,
    forwardIceCandidate,
    forwardIceCandidate,
    forwardOfferSDP,
    forwardAnserSDP,
    userLeft,
    endMeeting,
    forwardEvent
}