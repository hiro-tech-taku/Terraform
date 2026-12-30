```file automatically making script
"main.tf", "variables.tf", "outputs.tf" | ForEach-Object { if (-not (Test-Path $_)) { New-Item -ItemType File -Name $_ } }
```

```エイリアス内容の確認コマンド
$PROFILE
```

## 概要
- terraform importを行う具体的な手順について動画で解説します。

## 全体の流れ
既存リソースを取り込む手順は以下の通りです。

- 公式ドキュメントでimport対象のIDの指定方法を調べる
- aws.tfにて、importブロックを作成する
- terraform plan -generate-config-out=tmp.tf でresource定義を自動生成する
- terraform applyで取り込む(エラーが出たら不要なフィールドを削除)
- デフォルトフィールドを削除してスリムにする
- planを繰り返してNo chages状態を目指す
- module化してリファクタ
- terraform state mv でリソースアドレスを引っ越す

*注釈*
- tmp.tfをそのまま使うのはスマートではないので、aws.tfに移動させましょう。
- Terraformでは同じディレクトリ以下のtfファイルを読み取るのでスコープは同じです。
- tmp.tfは削除しましょう。
- terraform-tuiを起動して、vpcがTerraform管理下に置かれたことを確認
- module化するとリソースアドレスが変わるので、terraform state mvコマンドでアドレスを引っ越して、destroy and createの差分が出ないようにします。