//
//  MKSMDebuggerCell.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <MKBaseModuleLibrary/MKBaseCell.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKSMDebuggerCellModel : NSObject

@property (nonatomic, assign)NSInteger index;

@property (nonatomic, copy)NSString *timeMsg;

@property (nonatomic, assign)BOOL selected;

@property (nonatomic, copy)NSString *logInfo;

@end

@protocol MKSMDebuggerCellDelegate <NSObject>

- (void)sm_debuggerCellSelectedChanged:(NSInteger)index selected:(BOOL)selected;

@end

@interface MKSMDebuggerCell : MKBaseCell

@property (nonatomic, strong)MKSMDebuggerCellModel *dataModel;

@property (nonatomic, weak)id <MKSMDebuggerCellDelegate>delegate;

+ (MKSMDebuggerCell *)initCellWithTableView:(UITableView *)tableView;

@end

NS_ASSUME_NONNULL_END
