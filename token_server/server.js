require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { v4: uuidv4 } = require('uuid');
const jwt = require('jsonwebtoken');

const app = express();
app.use(cors());
app.use(express.json());

const HMS_APP_ACCESS_KEY = process.env.HMS_APP_ACCESS_KEY;
const HMS_APP_SECRET = process.env.HMS_APP_SECRET;

app.get('/token', (req, res) => {
    const { userId, role, roomId } = req.query;

    if (!HMS_APP_ACCESS_KEY || !HMS_APP_SECRET) {
        return res.status(500).json({ error: '100ms App Access Key and Secret are not configured in .env' });
    }
    
    if (!role) {
        return res.status(400).json({ error: 'role is required (e.g. host, guest, trainer, member)' });
    }

    try {
        const payload = {
            access_key: HMS_APP_ACCESS_KEY,
            room_id: roomId || process.env.DEFAULT_ROOM_ID,
            user_id: userId || uuidv4(),
            role: role,
            type: 'app',
            version: 2,
            iat: Math.floor(Date.now() / 1000),
            nbf: Math.floor(Date.now() / 1000)
        };

        const token = jwt.sign(
            payload,
            HMS_APP_SECRET,
            {
                algorithm: 'HS256',
                expiresIn: '24h',
                jwtid: uuidv4()
            }
        );

        res.json({ token });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Error generating token' });
    }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`Token server running on port ${PORT}`);
});
