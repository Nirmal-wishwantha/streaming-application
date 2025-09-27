// index.js - Clean version (remove deprecated options)
const express = require("express");
const app = express();
const mongoose = require("mongoose");
const { MONGO_DB_CONFIG } = require("./config/app.config");
const http = require("http");
const server = http.createServer(app);
const { initMeetingServer } = require("./meeting-server");

initMeetingServer(server);

// Clean MongoDB connection (no deprecated options needed)
mongoose.Promise = global.Promise;
mongoose.connect(MONGO_DB_CONFIG.DB)
    .then(() => {
        console.log("✅ Database connected successfully!");
    })
    .catch((error) => {
        console.error("❌ Database connection failed:", error.message);
        process.exit(1);
    });

// Middleware
app.use(express.json());
app.use("/api", require("./routes/app.routes"));

// Server startup
const PORT = process.env.PORT || 4000;
server.listen(PORT, () => {
    console.log(`🚀 Server running on http://localhost:${PORT}`);
    console.log(`📡 WebSocket server ready for connections`);
    console.log(`🗄️  MongoDB connected successfully`);
});