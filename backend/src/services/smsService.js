const twilio = require('twilio');

// Initialize Twilio client
const client = twilio(
    process.env.TWILIO_ACCOUNT_SID,
    process.env.TWILIO_AUTH_TOKEN
);

/**
 * Send SMS verification code
 * @param {string} phoneNumber - Phone number with country code (e.g., +77001234567)
 * @param {string} code - 6-digit verification code
 */
const sendVerificationSMS = async (phoneNumber, code) => {
    try {
        const message = await client.messages.create({
            body: `Ваш код подтверждения RentEase: ${code}. Код действителен 5 минут.`,
            from: process.env.TWILIO_PHONE_NUMBER,
            to: phoneNumber
        });

        console.log(`✅ SMS sent to ${phoneNumber}, SID: ${message.sid}`);
        return { success: true, sid: message.sid };
    } catch (error) {
        console.error('❌ Error sending SMS:', error);

        // Handle specific Twilio errors
        if (error.code === 21211) {
            throw new Error('Неверный формат номера телефона');
        } else if (error.code === 21608) {
            throw new Error('Номер телефона не может получать SMS');
        } else if (error.code === 21614) {
            throw new Error('Неверный номер отправителя');
        } else {
            throw new Error('Не удалось отправить SMS');
        }
    }
};

/**
 * Generate 6-digit verification code
 */
const generateVerificationCode = () => {
    return Math.floor(100000 + Math.random() * 900000).toString();
};

/**
 * Validate phone number format
 */
const validatePhoneNumber = (phoneNumber) => {
    // Must start with + and have 10-15 digits
    const phoneRegex = /^\+[1-9]\d{9,14}$/;
    return phoneRegex.test(phoneNumber);
};

module.exports = {
    sendVerificationSMS,
    generateVerificationCode,
    validatePhoneNumber
};
