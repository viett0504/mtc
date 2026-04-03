enum FilterEnum {
  all('Tất cả', 'all'),
  newFilter('mới', 'new'),
  inProcess('Đang thực hiện', 'inProcess'),
  compeleted('Đã hoàn thành', 'compeleted'),
  ;

  final String title;
  final String state;

  const FilterEnum(this.title, this.state);
}
