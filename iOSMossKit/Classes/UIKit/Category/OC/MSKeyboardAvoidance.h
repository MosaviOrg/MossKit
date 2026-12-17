//
//  MSKeyboardAvoidance.h
//  MossKit
//

#import <UIKit/UIKit.h>

/**
 Manages automatic view movement when the keyboard is shown or hidden.
 UITextField, UITextView, and UISearchBar are supported by default.
 */
@interface MSKeyboardAvoidance : NSObject <UIAppearance>

/**
 The view moved upward when the keyboard appears.

 The input view's parent is used by default. Tapping or swiping downward inside
 this view dismisses the keyboard.
 */
@property (nonatomic, weak) UIView *kbMovingView;

/// Additional spacing above the keyboard. The default value is 50 points.
@property (nonatomic, assign) CGFloat offset UI_APPEARANCE_SELECTOR;

/// Indicates whether automatic keyboard avoidance is enabled. The default is YES.
@property (nonatomic, assign) BOOL enable;

/**
 Starts keyboard observation and installs dismissal gestures.

 Custom controls that provide an inputView should call this method after
 successfully becoming the first responder.
 */
- (void)addObserverAndGesture;

/**
 Stops keyboard observation and removes dismissal gestures.

 Custom controls that provide an inputView should call this method after
 successfully resigning the first responder.
 */
- (void)removeObserverAndGesture;

@end

/**
 Provides keyboard avoidance configuration for supported input views.
 */
@interface UIView (MSKeyboardAvoidance)

/// The keyboard avoidance configuration associated with the receiver.
@property (nonatomic, strong, readonly) MSKeyboardAvoidance *kbMoving;

@end
