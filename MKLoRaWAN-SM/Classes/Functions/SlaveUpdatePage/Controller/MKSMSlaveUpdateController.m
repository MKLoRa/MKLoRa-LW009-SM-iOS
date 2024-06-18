//
//  MKSMSlaveUpdateController.m
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/17.
//  Copyright © 2024 lovexiaoxia. All rights reserved.
//

#import "MKSMSlaveUpdateController.h"

#import "Masonry.h"
#import "MKBaseTableView.h"
#import "MKMacroDefines.h"
#import "UIView+MKAdd.h"

#import "MKNormalTextCell.h"
#import "MKHudManager.h"

#import "MKSMCentralManager.h"

#import "MKSMSlaveUpdateModel.h"

@interface MKSMSlaveUpdateController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong)MKBaseTableView *tableView;

@property (nonatomic, strong)NSMutableArray *dataList;

@property (nonatomic, strong)MKSMSlaveUpdateModel *dfuModule;

@property (nonatomic, strong)dispatch_queue_t monitorQueue;

@property (nonatomic, strong)dispatch_source_t monitorSource;

@end

@implementation MKSMSlaveUpdateController

- (void)dealloc {
    NSLog(@"MKSMSlaveUpdateController销毁");
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    if (self.monitorSource) {
        dispatch_cancel(self.monitorSource);
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    self.navigationController.interactivePopGestureRecognizer.enabled = YES;
}

- (void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    //本页面禁止右划退出手势
    self.navigationController.interactivePopGestureRecognizer.enabled = NO;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self loadSubViews];
    [self loadFileList];
    [self startMonitoringDFUFiles];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(receiveSlaveUpdateResult:)
                                                 name:mk_sm_receiveSlaveUpdateResultNotification
                                               object:nil];
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44.f;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    MKNormalTextCellModel *firmwareModel = self.dataList[indexPath.row];
    if (!ValidStr(firmwareModel.leftMsg)) {
        [self.view showCentralToast:@"Firmware cannot be empty!"];
        return;
    }
    //抛出该通知，设备信息页面再次返回不需要读取任何数据了，防止出现读取错误
    [[NSNotificationCenter defaultCenter] postNotificationName:@"mk_sm_startDfuProcessNotification" object:nil];
    NSString *document = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
    NSString *filePath = [document stringByAppendingPathComponent:firmwareModel.leftMsg];
    self.leftButton.enabled = NO;
    //BLE升级
    [[MKHudManager share] showHUDWithTitle:@"Sending..." inView:self.view isPenetration:NO];
    @weakify(self);
    [self.dfuModule updateWithFileUrl:filePath  sucBlock:^{
        @strongify(self);
        [[MKHudManager share] showHUDWithTitle:@"Waiting for result" inView:self.view isPenetration:NO];
    } failedBlock:^(NSError * _Nonnull error) {
        @strongify(self);
        [[MKHudManager share] showHUDWithTitle:@"Opps!Slave DFU Failed. Please try again!" inView:self.view isPenetration:NO];
        [self performSelector:@selector(updateComplete) withObject:nil afterDelay:1.f];
    }];
}

#pragma mark - UITableViewDataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MKNormalTextCell *cell = [MKNormalTextCell initCellWithTableView:tableView];
    cell.dataModel = self.dataList[indexPath.row];
    return cell;
}

#pragma mark - note
- (void)receiveSlaveUpdateResult:(NSNotification *)note {
    NSString *result = note.userInfo[@"result"];
    if (!ValidStr(result)) {
        return;
    }
    [self updateComplete];
}

#pragma mark -
- (void)updateComplete {
    self.leftButton.enabled = YES;
    [[MKHudManager share] hide];
//    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - 监听文件
- (void)startMonitoringDFUFiles {
    NSString *directoryPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
    NSURL *directoryURL = [NSURL URLWithString:directoryPath];
    int filedes = open([[directoryURL path] fileSystemRepresentation], O_EVTONLY);
    if (filedes < 0) {
        return;
    }
    // 创建 dispatch queue, 当文件改变事件发生时会发送到该 queue
    self.monitorQueue = dispatch_queue_create("ZFileMonitorQueue", 0);
    
    // 创建 GCD source. 将用于监听 file descriptor 来判断是否有文件写入操作
    self.monitorSource = dispatch_source_create(DISPATCH_SOURCE_TYPE_VNODE, filedes, DISPATCH_VNODE_WRITE, self.monitorQueue);
    // 当文件发生改变时会调用该 block
    @weakify(self);
    dispatch_source_set_event_handler(self.monitorSource, ^{
        @strongify(self);
        // 在文件发生改变时发出通知
        dispatch_async(dispatch_get_main_queue(), ^{
            //监听到有文件了
            [self loadFileList];
        });
    });
    
    // 当文件监听停止时会调用该 block
    dispatch_source_set_cancel_handler(self.monitorSource, ^{
        // 关闭文件监听时, 关闭该 file descriptor
        close(filedes);
    });
    
    // 开始监听文件
    dispatch_resume(self.monitorSource);
}

- (NSArray *)currentFileList{
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSError *error;
    // 获取指定路径对应文件夹下的所有文件
    NSString *document = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
    NSArray *fileList = [fileManager contentsOfDirectoryAtPath:document error:&error];
    return fileList;
}

- (void)loadFileList {
    NSArray *list = [self currentFileList];
    if (ValidArray(list)) {
        [self.dataList removeAllObjects];
        for (NSInteger i = 0; i < list.count; i ++) {
            MKNormalTextCellModel *model = [[MKNormalTextCellModel alloc] init];
            model.leftMsg = list[i];
            [self.dataList addObject:model];
        }
        [self.tableView reloadData];
    }
}

- (void)loadSubViews {
    self.defaultTitle = @"Slave Update";
    [self.rightButton setHidden:YES];
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(0);
        make.right.mas_equalTo(0);
        make.top.mas_equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.bottom.mas_equalTo(self.view.mas_safeAreaLayoutGuideBottom);
    }];
}

#pragma mark - getter
- (MKBaseTableView *)tableView {
    if (!_tableView) {
        _tableView = [[MKBaseTableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.backgroundColor = COLOR_WHITE_MACROS;
        _tableView.delegate = self;
        _tableView.dataSource = self;
    }
    return _tableView;
}

- (NSMutableArray *)dataList {
    if (!_dataList) {
        _dataList = [NSMutableArray array];
    }
    return _dataList;
}

- (MKSMSlaveUpdateModel *)dfuModule {
    if (!_dfuModule) {
        _dfuModule = [[MKSMSlaveUpdateModel alloc] init];
    }
    return _dfuModule;
}

@end
