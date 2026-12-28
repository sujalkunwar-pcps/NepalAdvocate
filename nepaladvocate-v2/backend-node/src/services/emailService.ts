import nodemailer, { Transporter } from 'nodemailer';
import { config } from '../config';

interface EmailOptions {
  to: string;
  subject: string;
  text?: string;
  html?: string;
}

class EmailService {
  private transporter: Transporter | null = null;

  private getTransporter(): Transporter {
    if (!this.transporter) {
      this.transporter = nodemailer.createTransport({
        host: config.email.host,
        port: config.email.port,
        secure: config.email.secure,
        connectionTimeout: 5000,
        greetingTimeout: 5000,
        socketTimeout: 6000,
        auth: config.email.user && config.email.pass
          ? { user: config.email.user, pass: config.email.pass }
          : undefined,
      });
    }
    return this.transporter;
  }

  /**
   * Whether SMTP credentials are configured. Without EMAIL_USER / EMAIL_PASS
   * (a Gmail App Password) verification emails can never be delivered.
   */
  get isConfigured(): boolean {
    return !!(config.email.user && config.email.pass);
  }

  async sendEmail(options: EmailOptions): Promise<void> {
    if (!this.isConfigured) {
      throw new Error(
        'Email service is not configured. Set EMAIL_USER and EMAIL_PASS (Gmail App Password) in backend/.env and restart the server.'
      );
    }

    const mailOptions = {
      // Gmail SMTP requires the From address to match the authenticated account,
      // so fall back to the configured user when EMAIL_FROM is not set.
      from: `"${config.email.fromName}" <${config.email.from || config.email.user}>`,
      to: options.to,
      subject: options.subject,
      text: options.text,
      html: options.html,
    };

    try {
      const sendPromise = this.getTransporter().sendMail(mailOptions);
      const timeoutPromise = new Promise<never>((_, reject) =>
        setTimeout(() => reject(new Error('SMTP connection timed out after 6s')), 6000)
      );
      await Promise.race([sendPromise, timeoutPromise]);
      console.log(`[Email] Sent to ${options.to}: ${options.subject}`);
    } catch (err: any) {
      console.error(`[Email] Failed to send to ${options.to}:`, err.message);
      throw err;
    }
  }

  async sendOTP(
    email: string,
    otp: string,
    purpose: 'registration' | 'password-reset' = 'registration',
    recipientName?: string,
    role?: string
  ): Promise<void> {
    const purposeText = purpose === 'registration' ? 'account registration' : 'password reset';
    const subject = purpose === 'registration'
      ? 'NepalAdvocate - Verify Your Email to Activate Your Account'
      : 'NepalAdvocate - Password Reset Code';

    const greeting = recipientName ? `Hello ${recipientName},` : 'Hello,';
    const roleLabel = role === 'LAWYER' ? 'Advocate / Lawyer' : 'Citizen / Client';
    const introLine = purpose === 'registration'
      ? `Thank you for creating a <strong>${roleLabel}</strong> account on NepalAdvocate. Please enter the 6-digit verification code below in the app to verify your email and activate your account:`
      : 'We received a request to reset your password. Use the 6-digit verification code below:';

    const html = `
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>NepalAdvocate Verification Code</title>
      </head>
      <body style="font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; margin: 0; padding: 0; background-color: #f3f4f6;">
        <table width="100%" cellpadding="0" cellspacing="0" border="0">
          <tr>
            <td align="center" style="padding: 40px 20px;">
              <table width="100%" max-width="600" cellpadding="0" cellspacing="0" border="0" style="background-color: #ffffff; border-radius: 12px; box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);">
                <tr>
                  <td align="center" style="padding: 40px 30px 30px 30px;">
                    <div style="width: 56px; height: 56px; background-color: #2563EB; border-radius: 14px; display: inline-flex; align-items: center; justify-content: center; margin-bottom: 24px;">
                      <span style="color: #ffffff; font-size: 24px;">⚖️</span>
                    </div>
                    <h1 style="color: #1f2937; font-size: 24px; font-weight: 700; margin: 0 0 12px 0; text-align: center;">NepalAdvocate</h1>
                    <p style="color: #1f2937; font-size: 16px; font-weight: 600; margin: 0 0 12px 0; text-align: center;">${greeting}</p>
                    <p style="color: #4b5563; font-size: 15px; line-height: 24px; margin: 0 0 24px 0; text-align: center;">
                      ${introLine}
                    </p>
                    <div style="background-color: #f3f4f6; border: 2px dashed #2563EB; border-radius: 8px; padding: 20px; text-align: center; margin: 0 0 24px 0;">
                      <span style="color: #2563EB; font-size: 32px; font-weight: 800; letter-spacing: 8px; font-family: monospace;">${otp}</span>
                    </div>
                    <p style="color: #6b7280; font-size: 14px; line-height: 20px; margin: 0 0 24px 0; text-align: center;">
                      This code will expire in 10 minutes. If you did not create this account, please ignore this email.
                    </p>
                  </td>
                </tr>
                <tr>
                  <td align="center" style="padding: 24px 30px 40px 30px; border-top: 1px solid #e5e7eb;">
                    <p style="color: #9ca3af; font-size: 12px; text-align: center; margin: 0;">
                      © 2026 NepalAdvocate. All rights reserved.
                    </p>
                  </td>
                </tr>
              </table>
            </td>
          </tr>
        </table>
      </body>
      </html>
    `;

    const text = `${greeting} Your NepalAdvocate verification code for ${purposeText} is: ${otp}. This code will expire in 10 minutes.`;

    await this.sendEmail({
      to: email,
      subject,
      text,
      html,
    });
  }

  async sendAccountVerifiedEmail(email: string, recipientName: string, role: string): Promise<void> {
    if (!this.isConfigured) return;

    const roleLabel = role === 'LAWYER' ? 'Advocate / Lawyer' : 'Citizen / Client';
    const nextStep = role === 'LAWYER'
      ? 'Your advocate profile has been created and queued for Nepal Bar Council verification by the admin team.'
      : 'You can now sign in, consult verified advocates, use the Mr. Lawyer AI assistant, and manage documents in your Legal Vault.';

    const html = `
      <!DOCTYPE html>
      <html>
      <body style="font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; margin: 0; padding: 24px; background-color: #f3f4f6;">
        <table width="100%" max-width="600" cellpadding="0" cellspacing="0" border="0" style="margin: 0 auto; background-color: #ffffff; border-radius: 12px; padding: 32px;">
          <tr>
            <td>
              <h2 style="color: #1E3A8A; margin: 0 0 12px 0;">Welcome to NepalAdvocate, ${recipientName}!</h2>
              <p style="color: #374151; font-size: 15px; line-height: 22px;">
                Your email address has been verified and your <strong>${roleLabel}</strong> account is now active.
              </p>
              <p style="color: #4b5563; font-size: 14px; line-height: 21px;">${nextStep}</p>
              <p style="color: #9ca3af; font-size: 12px; margin-top: 24px;">© 2026 NepalAdvocate</p>
            </td>
          </tr>
        </table>
      </body>
      </html>
    `;

    await this.sendEmail({
      to: email,
      subject: 'NepalAdvocate - Account Verified & Active',
      text: `Welcome to NepalAdvocate, ${recipientName}! Your ${roleLabel} account is now verified and active.`,
      html,
    });
  }
}

export const emailService = new EmailService();
export default emailService;
