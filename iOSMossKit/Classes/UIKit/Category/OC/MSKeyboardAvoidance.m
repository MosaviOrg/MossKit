//
//  MSKeyboardAvoidance.m
//  MossKit
//

#import "MSKeyboardAvoidance.h"
#import <objc/runtime.h>

const char * const ASSOCIATEDOBJECT_KEY_MSKEYBOARD_AVOIDANCE = "ASSOCIATEDOBJECT_KEY_MSKEYBOARD_AVOIDANCE";

typedef BOOL (*MS_LPFNFirstResponder)(id, SEL);
typedef void (*MS_LPFNDidMoveToSuperview)(id, SEL);

MS_LPFNFirstResponder MS_defaultTextFieldBecomeFirstResponder = NULL;
MS_LPFNFirstResponder MS_defaultTextFieldResignFirstResponder = NULL;
MS_LPFNFirstResponder MS_defaultTextViewBecomeFirstResponder = NULL;
MS_LPFNFirstResponder MS_defaultTextViewResignFirstResponder = NULL;
MS_LPFNFirstResponder MS_defaultSearchBarBecomeFirstResponder = NULL;
MS_LPFNFirstResponder MS_defaultSearchBarResignFirstResponder = NULL;
MS_LPFNDidMoveToSuperview MS_defaultViewDidMoveToSuperview = NULL;

static CGFloat MS_keyboardHeight = 0;

#pragma mark - Responder Hooks

BOOL MSTextFieldBecomeFirstResponder(UIView *self, SEL _cmd) {
    BOOL ok = (BOOL)MS_defaultTextFieldBecomeFirstResponder(self, _cmd);
    if (ok) {
        [self.kbMoving addObserverAndGesture];
    }
    return ok;
}

BOOL MSTextFieldResignFirstResponder(UIView *self, SEL _cmd) {
    BOOL ok = (BOOL)MS_defaultTextFieldResignFirstResponder(self, _cmd);
    if (ok) {
        [self.kbMoving removeObserverAndGesture];
    }
    return ok;
}

BOOL MSTextViewBecomeFirstResponder(UIView *self, SEL _cmd) {
    BOOL ok = (BOOL)MS_defaultTextViewBecomeFirstResponder(self, _cmd);
    if (ok) {
        [self.kbMoving addObserverAndGesture];
    }
    return ok;
}

BOOL MSTextViewResignFirstResponder(UIView *self, SEL _cmd) {
    BOOL ok = (BOOL)MS_defaultTextViewResignFirstResponder(self, _cmd);
    if (ok) {
        [self.kbMoving removeObserverAndGesture];
    }
    return ok;
}

BOOL MSSearchBarBecomeFirstResponder(UIView *self, SEL _cmd) {
    BOOL ok = (BOOL)MS_defaultSearchBarBecomeFirstResponder(self, _cmd);
    if (ok) {
        [self.kbMoving addObserverAndGesture];
    }
    return ok;
}

BOOL MSSearchBarResignFirstResponder(UIView *self, SEL _cmd) {
    BOOL ok = (BOOL)MS_defaultSearchBarResignFirstResponder(self, _cmd);
    if (ok) {
        [self.kbMoving removeObserverAndGesture];
    }
    return ok;
}

void MSViewDidMoveToSuperview(UIView *self, SEL _cmd) {
    MS_defaultViewDidMoveToSuperview(self, _cmd);

    if (([self isKindOfClass:[UITextField class]] ||
         [self isKindOfClass:[UITextView class]] ||
         [self.class instancesRespondToSelector:@selector(setInputView:)]) &&
        self.kbMoving.kbMovingView == nil) {
        if (![self isKindOfClass:NSClassFromString(@"UISearchBarTextField")]) {
            self.kbMoving.kbMovingView = self.superview;
        }
    }
}

#pragma mark - Appearance Proxy

@interface MSKeyboardAvoidanceProxy : NSProxy

@property (nonatomic) NSMutableArray *invocations;

- (void)loadInvocations:(MSKeyboardAvoidance *)kbMoving;

@end

@implementation MSKeyboardAvoidanceProxy

- (id)init {
    _invocations = [[NSMutableArray alloc] init];
    return self;
}

- (void)forwardInvocation:(NSInvocation *)invocation {
    [invocation retainArguments];
    [self.invocations addObject:invocation];
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)selector {
    return [MSKeyboardAvoidance instanceMethodSignatureForSelector:selector];
}

- (void)loadInvocations:(MSKeyboardAvoidance *)kbMoving {
    for (NSInvocation *invocation in self.invocations) {
        [invocation setTarget:kbMoving];
        [invocation invoke];
    }
}

@end

#pragma mark - Keyboard Avoidance

@interface MSKeyboardAvoidance ()

@property (nonatomic) UITapGestureRecognizer *tapGesture;
@property (nonatomic) UISwipeGestureRecognizer *swipeGesture;
@property (nonatomic, assign) UIView *txtView;

- (id)initWithOwner:(UIView *)txtView;
- (void)movingView;

@end

@implementation MSKeyboardAvoidance

#pragma mark - Lifecycle

- (id)initWithOwner:(UIView *)txtView {
    self = [self init];
    if (self != nil) {
        _txtView = txtView;
        _offset = 50;
        _enable = true;
        [((MSKeyboardAvoidanceProxy *)[MSKeyboardAvoidance appearance]) loadInvocations:self];
    }
    return self;
}

- (void)dealloc {
    [self removeObserverAndGesture];
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:UIKeyboardWillShowNotification
                                                  object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:UIKeyboardWillHideNotification
                                                  object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:UIKeyboardWillChangeFrameNotification
                                                  object:nil];
}

#pragma mark - Configuration

- (void)setKbMovingView:(UIView *)kbMovingView {
    [self removeObserverAndGesture];
    _kbMovingView = kbMovingView;
}

#pragma mark - Observer and Gesture

- (void)addObserverAndGesture {
    if (!self.enable) {
        return;
    }

    if (self.kbMovingView != nil) {
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(handleKeyboardWillShow:)
                                                     name:UIKeyboardWillShowNotification
                                                   object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(handleKeyboardWillHide:)
                                                     name:UIKeyboardWillHideNotification
                                                   object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(handleKeyboardWillChange:)
                                                     name:UIKeyboardWillChangeFrameNotification
                                                   object:nil];

        if (self.tapGesture == nil) {
            self.tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self
                                                                      action:@selector(handleGesture:)];
        }

        if (self.swipeGesture == nil) {
            self.swipeGesture = [[UISwipeGestureRecognizer alloc] initWithTarget:self
                                                                          action:@selector(handleGesture:)];
            self.swipeGesture.direction = UISwipeGestureRecognizerDirectionDown;
        }

        [self.kbMovingView addGestureRecognizer:self.tapGesture];
        [self.kbMovingView addGestureRecognizer:self.swipeGesture];
    }

    [self movingView];
}

- (void)removeObserverAndGesture {
    if (self.kbMovingView != nil) {
        [[NSNotificationCenter defaultCenter] removeObserver:self
                                                        name:UIKeyboardWillShowNotification
                                                      object:nil];
        [[NSNotificationCenter defaultCenter] removeObserver:self
                                                        name:UIKeyboardWillHideNotification
                                                      object:nil];
        [[NSNotificationCenter defaultCenter] removeObserver:self
                                                        name:UIKeyboardWillChangeFrameNotification
                                                      object:nil];

        if (self.tapGesture != nil && self.swipeGesture != nil) {
            [self.kbMovingView removeGestureRecognizer:self.tapGesture];
            [self.kbMovingView removeGestureRecognizer:self.swipeGesture];
        }
    }
}

#pragma mark - Event Handling

- (void)handleKeyboardWillShow:(NSNotification *)noti {
    if (self.kbMovingView != nil && [self.txtView isFirstResponder]) {
        NSDictionary *userInfo = [noti userInfo];
        NSValue *aValue = [userInfo objectForKey:UIKeyboardFrameEndUserInfoKey];
        CGFloat keyboardHeight = [aValue CGRectValue].size.height;
        MS_keyboardHeight = keyboardHeight;
        [self movingView:keyboardHeight];
    }
}

- (void)handleKeyboardWillHide:(NSNotification *)noti {
    if (self.kbMovingView != nil) {
        if (!CGAffineTransformIsIdentity(self.kbMovingView.transform)) {
            [UIView animateWithDuration:0.3 animations:^{
                self.kbMovingView.transform = CGAffineTransformIdentity;
            }];
        }
    }
}

- (void)handleKeyboardWillChange:(NSNotification *)noti {
    [self handleKeyboardWillShow:noti];
}

- (void)handleGesture:(UIGestureRecognizer *)gesture {
    if (self.kbMovingView != nil) {
        [self.txtView resignFirstResponder];
    }
}

#pragma mark - Movement

- (void)movingView NS_EXTENSION_UNAVAILABLE("This method is unavailable in app extensions.") {
    if (self.kbMovingView != nil) {
        UIWindow *windowTemp = nil;
        for (UIWindow *w in [[UIApplication sharedApplication] windows]) {
            if ([NSStringFromClass([w class]) isEqualToString:@"UITextEffectsWindow"]) {
                windowTemp = w;
                break;
            }
        }

        if (windowTemp != nil && !windowTemp.isHidden) {
            if (windowTemp.subviews.count > 0) {
                NSInteger height = 252;
                if (self.txtView.inputView != nil) {
                    height = CGRectGetHeight(self.txtView.inputView.bounds);
                    if (self.txtView.inputAccessoryView != nil) {
                        height += CGRectGetHeight(self.txtView.inputAccessoryView.bounds);
                    } else {
                        height += 36;
                    }
                } else if (MS_keyboardHeight > 0) {
                    height = MS_keyboardHeight;
                } else;

                [self movingView:height];
            }
        }
    }
}

- (void)movingView:(CGFloat)keyboardHeight {
    CGRect rect = [self.txtView convertRect:self.txtView.bounds toView:self.txtView.window];
    CGFloat h = rect.origin.y + rect.size.height - (self.txtView.window.bounds.size.height - keyboardHeight);
    if (h > 0) {
        CGAffineTransform at = CGAffineTransformMakeTranslation(0, -1 * (h + self->_offset - self.kbMovingView.transform.ty));
        [UIView animateWithDuration:0.3 animations:^{
            self.kbMovingView.transform = at;
        }];
    } else {
        if (!CGAffineTransformIsIdentity(self.kbMovingView.transform)) {
            CGAffineTransform at = CGAffineTransformMakeTranslation(0, -1 * (h + _offset - self.kbMovingView.transform.ty));
            if (at.ty > 0) {
                at = CGAffineTransformIdentity;
            }

            [UIView animateWithDuration:0.3 animations:^{
                self.kbMovingView.transform = at;
            }];
        }
    }
}

#pragma mark - UIAppearance

+ (instancetype)appearance {
    static MSKeyboardAvoidanceProxy *proxy = nil;
    if (proxy == nil) {
        proxy = [[MSKeyboardAvoidanceProxy alloc] init];
    }
    return (MSKeyboardAvoidance *)proxy;
}

+ (instancetype)appearanceWhenContainedIn:(Class<UIAppearanceContainer>)ContainerClass, ... {
    return [self appearance];
}

@end

#pragma mark - UIView Category

@implementation UIView (MSKeyboardAvoidance)

#pragma mark - Runtime Hook

+ (void)load {
    MS_defaultTextFieldBecomeFirstResponder = (MS_LPFNFirstResponder)class_replaceMethod(
        [UITextField class],
        @selector(becomeFirstResponder),
        (IMP)&MSTextFieldBecomeFirstResponder,
        "@:"
    );
    MS_defaultTextFieldResignFirstResponder = (MS_LPFNFirstResponder)class_replaceMethod(
        [UITextField class],
        @selector(resignFirstResponder),
        (IMP)&MSTextFieldResignFirstResponder,
        "@:"
    );
    MS_defaultTextViewBecomeFirstResponder = (MS_LPFNFirstResponder)class_replaceMethod(
        [UITextView class],
        @selector(becomeFirstResponder),
        (IMP)&MSTextViewBecomeFirstResponder,
        "@:"
    );
    MS_defaultTextViewResignFirstResponder = (MS_LPFNFirstResponder)class_replaceMethod(
        [UITextView class],
        @selector(resignFirstResponder),
        (IMP)&MSTextViewResignFirstResponder,
        "@:"
    );
    MS_defaultViewDidMoveToSuperview = (MS_LPFNDidMoveToSuperview)class_replaceMethod(
        [UIView class],
        @selector(didMoveToSuperview),
        (IMP)&MSViewDidMoveToSuperview,
        "@:"
    );
}

#pragma mark - Public

- (MSKeyboardAvoidance *)kbMoving {
    MSKeyboardAvoidance *kbMoving = objc_getAssociatedObject(
        self,
        ASSOCIATEDOBJECT_KEY_MSKEYBOARD_AVOIDANCE
    );
    if (kbMoving == nil) {
        kbMoving = [[MSKeyboardAvoidance alloc] initWithOwner:self];
        objc_setAssociatedObject(
            self,
            ASSOCIATEDOBJECT_KEY_MSKEYBOARD_AVOIDANCE,
            kbMoving,
            OBJC_ASSOCIATION_RETAIN_NONATOMIC
        );
    }
    return kbMoving;
}

#pragma mark - Private

- (UITextField *)findSearchBarTextField {
    if ([self isKindOfClass:[UITextField class]]) {
        return (UITextField *)self;
    }

    for (UIView *sbv in self.subviews) {
        UITextField *retv = [sbv findSearchBarTextField];
        if (retv != nil) {
            return retv;
        }
    }
    return nil;
}

@end
