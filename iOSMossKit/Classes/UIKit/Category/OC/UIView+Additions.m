//
//  UIView+Additions.m
//  MOSS
//

#import <objc/runtime.h>

#import "UIView+Additions.h"
#import "NSObject+Additions.h"

@implementation UIView (Additions)

#pragma mark - Public
- (UIEdgeInsets)oc_hitTestEdgeInsets {
    NSValue *value = objc_getAssociatedObject(self, _cmd);
    if (value) {
        return value.UIEdgeInsetsValue;
    }
    return UIEdgeInsetsZero;
}

- (void)setOc_hitTestEdgeInsets:(UIEdgeInsets)oc_hitTestEdgeInsets {
    NSValue *value = [NSValue valueWithUIEdgeInsets:oc_hitTestEdgeInsets];
    objc_setAssociatedObject(self, @selector(oc_hitTestEdgeInsets), value, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

#pragma mark - Private
+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        [self swizzleInstanceMethod:@selector(pointInside:withEvent:) with:@selector(_pointInside:withEvent:)];
    });
}

- (BOOL)_pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    if (UIEdgeInsetsEqualToEdgeInsets(self.oc_hitTestEdgeInsets, UIEdgeInsetsZero)) {
        return [self _pointInside:point withEvent:event];
    }
    CGRect hitFrame = UIEdgeInsetsInsetRect(self.bounds, self.oc_hitTestEdgeInsets);
    return CGRectContainsPoint(hitFrame, point);
}

@end
