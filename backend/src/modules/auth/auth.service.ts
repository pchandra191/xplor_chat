import { Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { User } from '../user/schemas/user.schema';
import { LoginDto, VerifyOtpDto, RegisterDto } from './dto/auth.dto';
import * as crypto from 'crypto';

@Injectable()
export class AuthService {
  private otpStore: Map<string, { otp: string; expiresAt: Date }> = new Map();

  constructor(
    @InjectModel(User.name) private userModel: Model<User>,
    private jwtService: JwtService,
  ) {}

  // Send OTP (mock implementation)
  async sendOtp(loginDto: LoginDto): Promise<{ message: string; tempToken: string }> {
    const { phoneNumber, countryCode } = loginDto;
    const fullPhone = `${countryCode}${phoneNumber}`;
    
    // Generate 6-digit OTP
    const otp = crypto.randomInt(100000, 999999).toString();
    
    // Store OTP with 5-minute expiration
    this.otpStore.set(fullPhone, {
      otp,
      expiresAt: new Date(Date.now() + 5 * 60 * 1000),
    });

    // In production, send via SMS (Twilio, etc.)
    console.log(`[MOCK SMS] OTP for ${fullPhone}: ${otp}`);
    
    // Generate temporary token for OTP verification
    const tempToken = this.jwtService.sign(
      { phone: fullPhone, type: 'otp-verification' },
      { expiresIn: '5m' }
    );

    return {
      message: 'OTP sent successfully',
      tempToken,
    };
  }

  // Verify OTP and login/register
  async verifyOtp(verifyOtpDto: VerifyOtpDto): Promise<{ accessToken: string; user: any }> {
    const { tempToken, otp } = verifyOtpDto;
    
    // Verify temp token
    let decoded: any;
    try {
      decoded = this.jwtService.verify(tempToken);
    } catch (error) {
      throw new UnauthorizedException('Invalid or expired token');
    }

    const { phone } = decoded;
    const storedOtp = this.otpStore.get(phone);

    if (!storedOtp) {
      throw new UnauthorizedException('OTP not found or expired');
    }

    if (new Date() > storedOtp.expiresAt) {
      this.otpStore.delete(phone);
      throw new UnauthorizedException('OTP expired');
    }

    if (storedOtp.otp !== otp) {
      throw new UnauthorizedException('Invalid OTP');
    }

    // OTP verified, clear from store
    this.otpStore.delete(phone);

    // Find or create user
    let user = await this.userModel.findOne({ phoneNumber: phone });
    
    if (!user) {
      // Create new user if not exists
      user = await this.userModel.create({
        phoneNumber: phone,
        username: `user_${phone.slice(-8)}`,
        isOnline: true,
        lastSeen: new Date(),
      });
    } else {
      // Update online status
      user.isOnline = true;
      user.lastSeen = new Date();
      await user.save();
    }

    // Generate JWT access token
    const accessToken = this.jwtService.sign({
      sub: user._id,
      phone: user.phoneNumber,
    });

    return {
      accessToken,
      user: {
        id: user._id,
        phoneNumber: user.phoneNumber,
        username: user.username,
        profilePicture: user.profilePicture,
        isOnline: user.isOnline,
      },
    };
  }

  // Register new user with additional details
  async register(registerDto: RegisterDto, userId: string): Promise<{ user: any }> {
    const { username, profilePicture } = registerDto;

    const user = await this.userModel.findByIdAndUpdate(
      userId,
      { username, profilePicture },
      { new: true }
    );

    if (!user) {
      throw new UnauthorizedException('User not found');
    }

    return {
      user: {
        id: user._id,
        phoneNumber: user.phoneNumber,
        username: user.username,
        profilePicture: user.profilePicture,
        isOnline: user.isOnline,
      },
    };
  }

  // Validate user from JWT token
  async validateUser(userId: string): Promise<User | null> {
    return await this.userModel.findById(userId);
  }

  // Logout
  async logout(userId: string): Promise<{ message: string }> {
    await this.userModel.findByIdAndUpdate(userId, {
      isOnline: false,
      lastSeen: new Date(),
    });

    return { message: 'Logged out successfully' };
  }
}