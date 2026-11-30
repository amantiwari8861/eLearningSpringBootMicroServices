package in.iamandroid.authservice.exception;

public class InvalidOAuthCodeException extends RuntimeException {

    public InvalidOAuthCodeException() {
        super("The sign-in code is invalid or expired.");
    }
}
