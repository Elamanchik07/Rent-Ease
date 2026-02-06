const nodemailer = require('nodemailer');

// Create reusable transporter
const createTransporter = () => {
    return nodemailer.createTransporter({
        service: 'gmail',
        auth: {
            user: process.env.EMAIL_USER,
            pass: process.env.EMAIL_PASSWORD
        }
    });
};

/**
 * Send password reset email with link (NOT code)
 */
const sendPasswordResetEmail = async (email, resetToken) => {
    const transporter = createTransporter();
    const resetUrl = `${process.env.CLIENT_URL}/reset-password?token=${resetToken}`;

    const mailOptions = {
        from: process.env.EMAIL_USER,
        to: email,
        subject: 'Восстановление пароля - RentEase',
        html: `
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
                <h2 style="color: #333;">Восстановление пароля</h2>
                <p>Вы запросили восстановление пароля для вашего аккаунта RentEase.</p>
                <p>Нажмите на кнопку ниже, чтобы создать новый пароль:</p>
                <div style="text-align: center; margin: 30px 0;">
                    <a href="${resetUrl}" 
                       style="background: #4CAF50; color: white; padding: 14px 28px; text-decoration: none; border-radius: 8px; display: inline-block; font-weight: bold;">
                        Сбросить пароль
                    </a>
                </div>
                <p>Или скопируйте эту ссылку в браузер:</p>
                <p style="background: #f5f5f5; padding: 10px; border-radius: 4px; word-break: break-all;">${resetUrl}</p>
                <p style="color: #666; font-size: 14px; margin-top: 20px;">
                    Ссылка действительна в течение <strong>10 минут</strong>.
                </p>
                <p style="color: #666; font-size: 14px;">
                    Если вы не запрашивали восстановление пароля, просто проигнорируйте это письмо. Ваш пароль останется без изменений.
                </p>
                <hr style="border: none; border-top: 1px solid #eee; margin: 20px 0;">
                <p style="color: #999; font-size: 12px;">RentEase - Платформа аренды недвижимости</p>
            </div>
        `
    };

    try {
        await transporter.sendMail(mailOptions);
        console.log(`✅ Password reset email sent to ${email}`);
        return { success: true };
    } catch (error) {
        console.error('❌ Error sending password reset email:', error);
        throw new Error('Не удалось отправить email');
    }
};

/**
 * Send email verification link
 */
const sendVerificationEmail = async (email, verificationToken) => {
    const transporter = createTransporter();
    const verifyUrl = `${process.env.APP_URL}/api/auth/verify-email/${verificationToken}`;

    const mailOptions = {
        from: process.env.EMAIL_USER,
        to: email,
        subject: 'Подтверждение email - RentEase',
        html: `
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
                <h2 style="color: #333;">Добро пожаловать в RentEase!</h2>
                <p>Спасибо за регистрацию. Пожалуйста, подтвердите ваш email адрес.</p>
                <div style="text-align: center; margin: 30px 0;">
                    <a href="${verifyUrl}" 
                       style="background: #4CAF50; color: white; padding: 14px 28px; text-decoration: none; border-radius: 8px; display: inline-block; font-weight: bold;">
                        Подтвердить Email
                    </a>
                </div>
                <p>Или скопируйте эту ссылку в браузер:</p>
                <p style="background: #f5f5f5; padding: 10px; border-radius: 4px; word-break: break-all;">${verifyUrl}</p>
                <p style="color: #666; font-size: 14px; margin-top: 20px;">
                    Ссылка действительна в течение <strong>24 часов</strong>.
                </p>
                <hr style="border: none; border-top: 1px solid #eee; margin: 20px 0;">
                <p style="color: #999; font-size: 12px;">RentEase - Платформа аренды недвижимости</p>
            </div>
        `
    };

    try {
        await transporter.sendMail(mailOptions);
        console.log(`✅ Verification email sent to ${email}`);
        return { success: true };
    } catch (error) {
        console.error('❌ Error sending verification email:', error);
        throw new Error('Не удалось отправить email');
    }
};

/**
 * Send welcome email after verification
 */
const sendWelcomeEmail = async (email, fullName) => {
    const transporter = createTransporter();

    const mailOptions = {
        from: process.env.EMAIL_USER,
        to: email,
        subject: 'Добро пожаловать в RentEase!',
        html: `
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px;">
                <h2 style="color: #333;">Здравствуйте, ${fullName}!</h2>
                <p>Ваш email успешно подтвержден.</p>
                <p>Теперь вы можете:</p>
                <ul>
                    <li>Размещать объявления об аренде</li>
                    <li>Искать недвижимость</li>
                    <li>Общаться с арендодателями и арендаторами</li>
                    <li>Сохранять избранные объявления</li>
                </ul>
                <div style="text-align: center; margin: 30px 0;">
                    <a href="${process.env.CLIENT_URL}" 
                       style="background: #4CAF50; color: white; padding: 14px 28px; text-decoration: none; border-radius: 8px; display: inline-block; font-weight: bold;">
                        Перейти в приложение
                    </a>
                </div>
                <hr style="border: none; border-top: 1px solid #eee; margin: 20px 0;">
                <p style="color: #999; font-size: 12px;">RentEase - Платформа аренды недвижимости</p>
            </div>
        `
    };

    try {
        await transporter.sendMail(mailOptions);
        console.log(`✅ Welcome email sent to ${email}`);
    } catch (error) {
        console.error('❌ Error sending welcome email:', error);
        // Don't throw - this is not critical
    }
};

module.exports = {
    sendPasswordResetEmail,
    sendVerificationEmail,
    sendWelcomeEmail
};
