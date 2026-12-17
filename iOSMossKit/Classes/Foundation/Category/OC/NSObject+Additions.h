//
//  NSObject+Additions.h
//  MOSS
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSObject (Additions)

+ (BOOL)swizzleInstanceMethod:(nonnull SEL)origSelector with:(nonnull SEL)newSelector;

+ (BOOL)swizzleClassMethod:(nonnull SEL)origSelector with:(nonnull SEL)newSelector;

@end

NS_ASSUME_NONNULL_END
