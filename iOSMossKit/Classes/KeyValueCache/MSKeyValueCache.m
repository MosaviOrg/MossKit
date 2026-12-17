//
//  MSKeyValueCache.m
//  MOSS
//

#import "MSKeyValueCache.h"

@interface MSKeyValueCache ()

@property (nonatomic, strong) MMKV *store;

@end

@implementation MSKeyValueCache

+ (instancetype)sharedInstance {
    static id __sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        __sharedInstance = [[self alloc] init];
    });
    return __sharedInstance;
}

- (instancetype)initWithName:(NSString *)name {
    self = [super init];
    if (self) {
        if (!name || name.length == 0) {
            _store = [MMKV defaultMMKV];
        } else {
            self.store = [MMKV mmkvWithID:name];
        }
    }
    return self;
}

- (instancetype)init {
    return [self initWithName:nil];
}

- (void)setObject:(nullable id)value forKey:(NSString *)defaultName {
    if (!value) {
        [self removeObjectForKey:defaultName];
        return;
    }

    if ([value isKindOfClass:[NSDictionary class]] ||
        [value isKindOfClass:[NSArray class]]) {
        @try {
            NSData *data = [NSJSONSerialization dataWithJSONObject:value options:0 error:nil];
            if (data) {
                [self.store setObject:data forKey:defaultName];
            }
        } @catch (NSException *exception) {
            NSLog(@"%@ %@", NSStringFromSelector(_cmd), exception);
        }
    }
    else {
        [self.store setObject:value forKey:defaultName];
    }
}

- (void)removeObjectForKey:(NSString *)defaultName {
    [self.store removeValueForKey:defaultName];
}

- (void)clearAll {
    [self.store clearAll];
}

- (BOOL)containsKey:(NSString *)key {
    return [self.store containsKey:key];
}

- (nullable NSString *)stringForKey:(NSString *)defaultName {
    return [self.store getObjectOfClass:[NSString class] forKey:defaultName];
}

- (nullable NSArray *)arrayForKey:(NSString *)defaultName {
    NSData *data = [self.store getObjectOfClass:[NSData class] forKey:defaultName];
    if (!data) {
        return nil;
    }
    id object = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:nil];
    if ([object isKindOfClass:[NSArray class]]) {
        return object;
    }
    return nil;
}

- (nullable NSDictionary<NSString *, id> *)dictionaryForKey:(NSString *)defaultName {
    NSData *data = [self.store getObjectOfClass:[NSData class] forKey:defaultName];
    if (!data) {
        return nil;
    }
    id object = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:nil];
    if ([object isKindOfClass:[NSDictionary class]]) {
        return object;
    }
    return nil;
}

- (nullable NSData *)dataForKey:(NSString *)defaultName {
    return [self.store getObjectOfClass:[NSData class] forKey:defaultName];
}

- (int32_t)int32ForKey:(NSString *)defaultName {
    return [self.store getInt32ForKey:defaultName];
}

- (int64_t)int64ForKey:(NSString *)defaultName {
    return [self.store getInt64ForKey:defaultName];
}

- (float)floatForKey:(NSString *)defaultName {
    return [self.store getFloatForKey:defaultName];
}

- (double)doubleForKey:(NSString *)defaultName {
    return [self.store getDoubleForKey:defaultName];
}

- (BOOL)boolForKey:(NSString *)defaultName {
    return [self.store getBoolForKey:defaultName];
}

- (nullable NSDate *)dateForKey:(NSString *)defaultName {
    return [self.store getDateForKey:defaultName];
}

- (void)setInt32:(int32_t)value forKey:(NSString *)defaultName {
    [self.store setInt32:value forKey:defaultName];
}

- (void)setInt64:(int64_t)value forKey:(NSString *)defaultName {
    [self.store setInt64:value forKey:defaultName];
}

- (void)setFloat:(float)value forKey:(NSString *)defaultName {
    [self.store setFloat:value forKey:defaultName];
}

- (void)setDouble:(double)value forKey:(NSString *)defaultName {
    [self.store setDouble:value forKey:defaultName];
}

- (void)setBool:(BOOL)value forKey:(NSString *)defaultName {
    [self.store setBool:value forKey:defaultName];
}

- (void)setDate:(NSDate *)value forKey:(NSString *)defaultName {
    [self.store setDate:value forKey:defaultName];
}

@end
