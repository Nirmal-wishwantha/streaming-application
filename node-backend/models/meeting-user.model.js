// models/meeting-user.model.js
const mongoose = require("mongoose");

const meetingUserSchema = new mongoose.Schema(
    {
        socketId: {
            type: String
        },
        meetingId: {
            type: mongoose.Schema.Types.ObjectId,
            ref: "Meeting",
        },
        userId: {
            type: String,
            required: true
        },
        joined: {
            type: Boolean,
            required: true,
            default: false
        },
        name: {
            type: String,
            required: true
        },
        isAlive: {
            type: Boolean,
            required: true,
            default: true
        }
    }, 
    { 
        timestamps: true 
    }
);

// Create indexes for better query performance
meetingUserSchema.index({ meetingId: 1 });
meetingUserSchema.index({ userId: 1 });
meetingUserSchema.index({ socketId: 1 });

const MeetingUser = mongoose.model("MeetingUser", meetingUserSchema);

module.exports = { meetingUser: MeetingUser };