import { Request, Response } from 'express';
import crypto from 'crypto';
import { config } from '../config';
import { db } from '../models/db';

export interface RecordedTransaction {
  transactionUuid: string;
  totalAmount: number;
  status: 'PENDING' | 'COMPLETE' | 'FAILED';
  productCode: string;
  transactionCode?: string;
  refId?: string;
  verifiedAt?: string;
}

const escapeHtml = (value: string): string =>
  value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');

export const recordedEsewaTransactions = new Map<string, RecordedTransaction>();

export const initiateEsewaPayment = async (req: Request, res: Response) => {
  try {
    const { amount, appointmentId } = req.body;

    const host = req.get('host') || `localhost:${config.port}`;
    const protocol = req.protocol || 'http';
    const serverBaseUrl = `${protocol}://${host}`;

    const totalAmount = parseFloat(amount ?? '2000');
    if (!Number.isFinite(totalAmount) || totalAmount <= 0) {
      return res.status(400).json({
        success: false,
        message: 'A valid positive payment amount is required.',
      });
    }

    const transactionUuid = `TXN_${Date.now()}_${Math.floor(1000 + Math.random() * 9000)}`;
    const productCode = config.esewa.productCode; // 'EPAYTEST'
    const secretKey = config.esewa.secretKey; // '8gBm/:&EnhH.1/q'

    // Message string format for eSewa v2 signature according to official docs:
    // https://developer.esewa.com.np/pages/Epay
    // total_amount=100,transaction_uuid=11-201-13,product_code=EPAYTEST
    const signatureData = `total_amount=${totalAmount},transaction_uuid=${transactionUuid},product_code=${productCode}`;
    const hmac = crypto.createHmac('sha256', secretKey);
    hmac.update(signatureData);
    const signature = hmac.digest('base64');

    recordedEsewaTransactions.set(transactionUuid, {
      transactionUuid,
      totalAmount,
      status: 'PENDING',
      productCode,
    });

    if (appointmentId && typeof appointmentId === 'string') {
      db.updateAppointment(appointmentId, { transactionUuid });
    }

    const paymentPayload = {
      amount: totalAmount.toString(),
      tax_amount: '0',
      total_amount: totalAmount.toString(),
      transaction_uuid: transactionUuid,
      product_code: productCode,
      product_service_charge: '0',
      product_delivery_charge: '0',
      success_url: `${serverBaseUrl}/api/payments/esewa/success`,
      failure_url: `${serverBaseUrl}/api/payments/esewa/failure`,
      signed_field_names: 'total_amount,transaction_uuid,product_code',
      signature,
      paymentUrl: config.esewa.paymentUrl,
    };

    return res.json({
      success: true,
      message: 'Official eSewa payment initiated successfully.',
      data: paymentPayload,
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to initiate eSewa payment.',
    });
  }
};

export const verifyEsewaPayment = async (req: Request, res: Response) => {
  try {
    const { transactionUuid, totalAmount, appointmentId } = req.body;

    if (!transactionUuid) {
      return res.status(400).json({
        success: false,
        message: 'transactionUuid is required for verification.',
      });
    }

    const recorded = recordedEsewaTransactions.get(transactionUuid);
    let status = recorded?.status || 'PENDING';

    if (status !== 'COMPLETE') {
      try {
        const verifyUrl = `${config.esewa.verifyUrl}?product_code=${config.esewa.productCode}&total_amount=${totalAmount || '2000'}&transaction_uuid=${transactionUuid}`;
        const response = await fetch(verifyUrl);
        if (response.ok) {
          const json: any = await response.json();
          if (json.status === 'COMPLETE') {
            status = 'COMPLETE';
            recordedEsewaTransactions.set(transactionUuid, {
              transactionUuid,
              totalAmount: parseFloat(totalAmount || '2000'),
              status: 'COMPLETE',
              productCode: config.esewa.productCode,
              refId: json.ref_id,
              verifiedAt: new Date().toISOString(),
            });
          }
        }
      } catch (e) {
        console.warn('eSewa status check error:', e);
      }
    }

    if (status === 'COMPLETE') {
      if (appointmentId) {
        db.updateAppointment(appointmentId, {
          paymentStatus: 'PAID',
          status: 'PENDING',
        });
      }

      return res.json({
        success: true,
        message: 'eSewa payment verified successfully.',
        data: {
          transactionUuid,
          status: 'COMPLETE',
          verifiedAt: new Date().toISOString(),
        },
      });
    } else {
      return res.status(400).json({
        success: false,
        message: 'eSewa payment is not yet completed or was cancelled.',
        data: {
          transactionUuid,
          status,
        },
      });
    }
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to verify eSewa payment.',
    });
  }
};

export const checkEsewaStatus = async (req: Request, res: Response) => {
  try {
    const { uuid } = req.params;
    const amount = req.query.amount ? req.query.amount.toString() : '2000';

    const recorded = recordedEsewaTransactions.get(uuid);
    if (recorded && recorded.status === 'COMPLETE') {
      return res.json({
        success: true,
        data: recorded,
      });
    }

    try {
      const verifyUrl = `${config.esewa.verifyUrl}?product_code=${config.esewa.productCode}&total_amount=${amount}&transaction_uuid=${uuid}`;
      const response = await fetch(verifyUrl);
      if (response.ok) {
        const json: any = await response.json();
        if (json.status === 'COMPLETE') {
          recordedEsewaTransactions.set(uuid, {
            transactionUuid: uuid,
            totalAmount: parseFloat(amount),
            status: 'COMPLETE',
            productCode: config.esewa.productCode,
            refId: json.ref_id,
            verifiedAt: new Date().toISOString(),
          });
          return res.json({
            success: true,
            data: {
              transactionUuid: uuid,
              status: 'COMPLETE',
              refId: json.ref_id,
            },
          });
        }
        return res.json({
          success: false,
          data: json,
        });
      }
    } catch (e) {}

    return res.json({
      success: false,
      data: {
        transactionUuid: uuid,
        status: recorded?.status || 'PENDING',
      },
    });
  } catch (error: any) {
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to check status',
    });
  }
};

export const renderEsewaAutoPostPage = async (req: Request, res: Response) => {
  try {
    const { uuid } = req.params;
    const amount = req.query.amount ? req.query.amount.toString() : '2000';
    const totalAmount = parseFloat(amount);
    if (!Number.isFinite(totalAmount) || totalAmount <= 0) {
      return res.status(400).send('Invalid payment amount.');
    }
    const transactionUuid = uuid || `TXN_${Date.now()}`;
    const productCode = config.esewa.productCode;
    const secretKey = config.esewa.secretKey;

    const host = req.get('host') || `192.168.10.70:${config.port}`;
    const protocol = req.protocol || 'http';
    const serverBaseUrl = `${protocol}://${host}`;

    const signatureData = `total_amount=${totalAmount},transaction_uuid=${transactionUuid},product_code=${productCode}`;
    const hmac = crypto.createHmac('sha256', secretKey);
    hmac.update(signatureData);
    const signature = hmac.digest('base64');

    const html = `
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>Connecting to eSewa Official Gateway...</title>
      <style>
        body {
          font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
          background: #f8fafc;
          display: flex;
          align-items: center;
          justify-content: center;
          height: 100vh;
          margin: 0;
        }
        .card {
          background: #ffffff;
          padding: 36px 32px;
          border-radius: 16px;
          box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.08);
          text-align: center;
          max-width: 440px;
          width: 90%;
        }
        .spinner {
          border: 4px solid #e2e8f0;
          border-top: 4px solid #60BB46;
          border-radius: 50%;
          width: 44px;
          height: 44px;
          animation: spin 0.9s linear infinite;
          margin: 24px auto;
        }
        @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }
        .btn {
          background: #60BB46;
          color: #ffffff;
          border: none;
          padding: 12px 24px;
          border-radius: 8px;
          font-weight: 600;
          cursor: pointer;
          font-size: 14px;
        }
      </style>
    </head>
    <body onload="document.forms[0].submit()">
      <div class="card">
        <h2 style="color: #60BB46; margin: 0 0 8px 0; font-size: 26px;">eSewa Official Gateway</h2>
        <p style="color: #64748b; font-size: 14px; margin: 0 0 16px 0;">Redirecting to official eSewa portal (rc-epay.esewa.com.np)...</p>
        <div class="spinner"></div>
        <p style="color: #0f172a; font-weight: 600; font-size: 14px;">Amount: NPR ${totalAmount.toLocaleString()}</p>
        <form method="POST" action="https://rc-epay.esewa.com.np/api/epay/main/v2/form">
          <input type="hidden" name="amount" value="${totalAmount}" />
          <input type="hidden" name="tax_amount" value="0" />
          <input type="hidden" name="total_amount" value="${totalAmount}" />
          <input type="hidden" name="transaction_uuid" value="${transactionUuid}" />
          <input type="hidden" name="product_code" value="${productCode}" />
          <input type="hidden" name="product_service_charge" value="0" />
          <input type="hidden" name="product_delivery_charge" value="0" />
          <input type="hidden" name="success_url" value="${serverBaseUrl}/api/payments/esewa/success" />
          <input type="hidden" name="failure_url" value="${serverBaseUrl}/api/payments/esewa/failure" />
          <input type="hidden" name="signed_field_names" value="total_amount,transaction_uuid,product_code" />
          <input type="hidden" name="signature" value="${signature}" />
          <noscript>
            <button type="submit" class="btn">Click here if not redirected automatically</button>
          </noscript>
        </form>
      </div>
    </body>
    </html>
    `;
    return res.send(html);
  } catch (error: any) {
    return res.status(500).send('Failed to prepare eSewa redirection.');
  }
};

export const handleEsewaSuccess = async (req: Request, res: Response) => {
  try {
    const { data } = req.query;
    let txInfo: any = {};
    if (data && typeof data === 'string') {
      try {
        const decoded = Buffer.from(data, 'base64').toString('utf-8');
        txInfo = JSON.parse(decoded);
      } catch {}
    }

    const transactionUuid = String(txInfo.transaction_uuid || txInfo.transaction_code || 'TXN');
    const parsedAmount = parseFloat(txInfo.total_amount || '2000');
    const totalAmount = Number.isFinite(parsedAmount) && parsedAmount > 0 ? parsedAmount : 2000;
    const transactionCode = String(txInfo.transaction_code || '');

    // Verify status with official eSewa Transaction Status API
    let verifiedStatus = 'PENDING';
    try {
      const verifyUrl = `${config.esewa.verifyUrl}?product_code=${config.esewa.productCode}&total_amount=${totalAmount}&transaction_uuid=${encodeURIComponent(transactionUuid)}`;
      const response = await fetch(verifyUrl);
      if (response.ok) {
        const json: any = await response.json();
        if (json.status) {
          verifiedStatus = json.status;
        }
      }
    } catch (e) {
      if (txInfo.status === 'COMPLETE') {
        verifiedStatus = 'COMPLETE';
      }
    }

    if (transactionUuid) {
      recordedEsewaTransactions.set(transactionUuid, {
        transactionUuid,
        totalAmount,
        status: verifiedStatus === 'COMPLETE' ? 'COMPLETE' : 'FAILED',
        productCode: config.esewa.productCode,
        transactionCode,
        verifiedAt: new Date().toISOString(),
      });
    }

    const appointments = db.appointments;
    const matched = appointments.find((a) => a.transactionUuid === transactionUuid);
    if (matched && verifiedStatus === 'COMPLETE') {
      db.updateAppointment(matched.id, {
        paymentStatus: 'PAID',
      });
    }

    const host = req.get('host') || `localhost:${config.port}`;
    const serverHostIp = host.split(':')[0] || 'localhost';
    const safeTxCode = escapeHtml(transactionCode || transactionUuid);
    const safeStatus = escapeHtml(String(verifiedStatus));

    const html = `
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>Payment Successful - NepalAdvocate</title>
      <style>
        body {
          font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
          background: #f0fdf4;
          display: flex;
          align-items: center;
          justify-content: center;
          height: 100vh;
          margin: 0;
        }
        .card {
          background: #ffffff;
          padding: 36px 32px;
          border-radius: 16px;
          box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.08);
          text-align: center;
          max-width: 460px;
          width: 90%;
        }
        .icon {
          width: 56px;
          height: 56px;
          border-radius: 50%;
          background: #dcfce7;
          color: #16a34a;
          display: flex;
          align-items: center;
          justify-content: center;
          font-size: 28px;
          margin: 0 auto 16px auto;
        }
        .btn {
          display: block;
          background: #16a34a;
          color: #ffffff;
          text-decoration: none;
          padding: 12px 28px;
          border-radius: 8px;
          font-weight: 600;
          margin-top: 16px;
          font-size: 15px;
        }
        .btn-secondary {
          background: #e2e8f0;
          color: #1e293b;
        }
      </style>
    </head>
    <body>
      <div class="card">
        <div class="icon">✓</div>
        <h2 style="color: #0f172a; margin: 0 0 8px 0;">Official eSewa Payment Confirmed!</h2>
        <p style="color: #64748b; font-size: 14px; margin: 0 0 16px 0;">Payment processed via eSewa official gateway (rc-epay.esewa.com.np). Your consultation request is now active.</p>
        <div style="background: #f8fafc; padding: 14px; border-radius: 8px; text-align: left; font-size: 13px; color: #334155; line-height: 1.7;">
          <strong>Merchant:</strong> EPAYTEST<br/>
          <strong>Transaction Code:</strong> ${safeTxCode}<br/>
          <strong>Amount Paid:</strong> NPR ${totalAmount.toLocaleString()}<br/>
          <strong>Status:</strong> ${safeStatus}
        </div>
        <a href="exp://${serverHostIp}:8081" class="btn">Open NepalAdvocate (Expo Go)</a>
        <a href="http://${serverHostIp}:8081" class="btn btn-secondary">Open Web Version</a>
      </div>
    </body>
    </html>
    `;
    return res.send(html);
  } catch (error) {
    return res.status(500).send('Failed to process eSewa payment callback.');
  }
};

export const handleEsewaFailure = async (req: Request, res: Response) => {
  const host = req.get('host') || '192.168.10.70:3000';
  const serverHostIp = host.split(':')[0] || '192.168.10.70';

  const html = `
  <!DOCTYPE html>
  <html lang="en">
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Payment Cancelled</title>
    <style>
      body { font-family: sans-serif; background: #fef2f2; display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; }
      .card { background: white; padding: 32px; border-radius: 12px; text-align: center; max-width: 400px; width: 90%; }
      .btn { display: inline-block; background: #ef4444; color: white; padding: 10px 20px; border-radius: 8px; text-decoration: none; margin-top: 16px; }
    </style>
  </head>
  <body>
    <div class="card">
      <h2 style="color: #ef4444;">eSewa Payment Not Completed</h2>
      <p style="color: #64748b;">The transaction was cancelled or declined. You can retry anytime.</p>
      <a href="exp://${serverHostIp}:8081" class="btn">Return to App</a>
    </div>
  </body>
  </html>
  `;
  return res.send(html);
};
