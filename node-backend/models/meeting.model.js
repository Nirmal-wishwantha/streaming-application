// models/meeting.model.js
const mongoose = require("mongoose");

const meetingSchema = new mongoose.Schema(
    {
        hostId: {
            type: String,
            required: true
        },
        hostName: {
            type: String,
            required: false
        },
        startTime: {
            type: Date,
            required: true,
            default: Date.now
        },
        meetingUsers: [
            {
                type: mongoose.Schema.Types.ObjectId,
                ref: "MeetingUser"
            }
        ]
    }, 
    {
        toJSON: {
            transform: function (doc, ret) {
                ret.id = ret._id.toString();
                delete ret._id;
                delete ret.__v;
            }
        },
        timestamps: true
    }
);

const Meeting = mongoose.model("Meeting", meetingSchema);

module.exports = { meeting: Meeting };