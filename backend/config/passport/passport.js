import passport from "passport";
import {Strategy as GoogleStrategy} from 'passport-google-oauth20'
import { ENV_VAR } from "../../../../backend_google_flutter/config/ENV_VAR/ENV_VAR.js";
import User from "../../models/user/user.model.js";
import Profile from "../../models/user/profile.model.js";



passport.use(
    new GoogleStrategy({
      clientID: ENV_VAR.GOOGLE_CLIENT_ID,
      clientSecret: ENV_VAR.GOOGLE_CLIENT_SECRET,
      callbackURL: ENV_VAR.GOOGLE_CALLBACK_URL,
    },async (accessToken, refreshToken, profile, done) => {
        try{
            const googleEmail = profile.emails[0].value;
            let user = await User.findOne({email: googleEmail})

            if(user){
                user.googleId = profile.id
                user.providers = 'google'
                await user.save()
                return done(null,user)
            }

             user = await User.create({
                googleId: profile.id,
                providers: 'google',
                email: googleEmail,
                role:"user",
                emailVerified: true,
                lastLogin: Date.now()

            })

            const userProfile = await Profile.create({
                userId: user._id,
                fullName: profile.displayName,
                avatar: {
                    url: profile.photos[0].value,
                    publicId: `google_avatar_${profile.id}`
                },
            })

            user.profileId = userProfile._id
            await user.save()

            return done(null,user)


        }catch(error){
            console.error('Error in Google Strategy:', error);
            return done(error, null);
        }
    })
)