//
//  MSKeyValueCache.h
//  MOSS
//

#import <Foundation/Foundation.h>
#import <MMKV/MMKV.h>

NS_ASSUME_NONNULL_BEGIN

NS_SWIFT_NAME(KeyValueCache)
@interface MSKeyValueCache : NSObject

@property (class, readonly, strong) MSKeyValueCache *sharedInstance NS_SWIFT_NAME(shared);

/// MSKeyValueCache with different name
/// - Parameter name: Cache space name
/// - Note: Defalut is sharedInstance
- (instancetype)initWithName:(nullable NSString *)name;

- (void)setObject:(nullable id)value forKey:(NSString *)defaultName;

- (void)removeObjectForKey:(NSString *)defaultName;

- (void)clearAll;

- (BOOL)containsKey:(NSString *)key;

- (nullable NSString *)stringForKey:(NSString *)defaultName;

- (nullable NSArray *)arrayForKey:(NSString *)defaultName;

- (nullable NSDictionary<NSString *, id> *)dictionaryForKey:(NSString *)defaultName;

- (nullable NSData *)dataForKey:(NSString *)defaultName;

- (int32_t)int32ForKey:(NSString *)defaultName;

- (int64_t)int64ForKey:(NSString *)defaultName;

- (float)floatForKey:(NSString *)defaultName;

- (double)doubleForKey:(NSString *)defaultName;

- (BOOL)boolForKey:(NSString *)defaultName;

- (nullable NSDate *)dateForKey:(NSString *)defaultName;

- (void)setInt32:(int32_t)value forKey:(NSString *)defaultName;

- (void)setInt64:(int64_t)value forKey:(NSString *)defaultName;

- (void)setFloat:(float)value forKey:(NSString *)defaultName;

- (void)setDouble:(double)value forKey:(NSString *)defaultName;

- (void)setBool:(BOOL)value forKey:(NSString *)defaultName;

- (void)setDate:(NSDate *)value forKey:(NSString *)defaultName;

@end

NS_ASSUME_NONNULL_END
