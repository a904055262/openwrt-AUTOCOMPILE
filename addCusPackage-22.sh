#!/usr/bin/env bash
sdir=$(cd "$(dirname "${BASH_SOURCE[0]}")"; pwd)
cd "$sdir"

basedir=package/cus
mkdir -p $basedir

# download -b branch -d tdir repo  dir1 dir2 .. dirN
download(){
	#set -x
	OPTIND=1
	# branch 获取
	local opt branch tdir
	while getopts 'd:b:' opt;do
		case $opt in
			b)
				branch=$OPTARG
			;;
			d)
				tdir=$OPTARG
			;;
			
		esac
	done
	
	[ "$branch" ] && {
		branch=" -b $branch "
	}
	
	if [ ! "$tdir" ];then 
		tdir=$basedir
		if [ ! "$tdir" ];then
			tdir=dldir
		fi
	fi
	
	
	if [ ! -d "$tdir" ];then
		mkdir -p "$tdir"
	fi
	
	shift $(($OPTIND - 1))
	OPTIND=1


	# 下载指定文件夹
	local repo=$1 
	shift 1
	#set +x
	

	local tmpdir=$(mktemp -d)
	
	while ! git clone --no-checkout $branch --depth 1 --filter tree:0  "$repo" "$tmpdir";do
		echo retry clone
		sleep 1
	done
	
	(
		cd "$tmpdir"
		git sparse-checkout set  "$@"
		while ! git checkout ;do
			echo retry checkout
			sleep 1
		done
	)
	
	# 复制到目标文件夹
	local dir
	for dir in "$@";do
		echo "$dir"
		rm -rf "$tdir/$(basename "$dir")"
		mv "$tmpdir/$dir" "$tdir"
	done
	
}



gitclone='git clone --depth 1 --filter tree:0 '


echo -下载luci-app-wechatpush
$gitclone https://github.com/tty228/luci-app-wechatpush $basedir/luci-app-wechatpush

$gitclone https://github.com/Zerogiven-OpenWRT-Packages/luci-app-podman.git $basedir/luci-app-podman

echo -下载 luci-app-oxidns
$gitclone https://github.com/svenshi/luci-app-oxidns.git $basedir/luci-app-oxidns



echo -下载bandix
download  https://github.com/timsaya/luci-app-bandix  \
	luci-app-bandix 
	
download  https://github.com/timsaya/openwrt-bandix  \
	openwrt-bandix


echo -下载immortalwrt app
download  https://github.com/immortalwrt/luci  \
	applications/luci-app-msd_lite \
	applications/luci-app-dufs 

download  https://github.com/immortalwrt/packages  \
	net/msd_lite \
	net/dufs 

echo -下载luci vantage
download  https://github.com/anothaDev/luci-theme-vantage  \
	luci-theme-vantage \
	luci-app-vantage \
	luci-app-vantage-traffic \
	luci-app-vantage-updater 
	

echo -下载 miniupnpd luci-app-upnp 允许私有地址转发
find package -type l -name 'miniupnpd'  -delete 
find package -type l -name 'luci-app-pnp'  -delete 


download https://github.com/jjm2473/packages \
	net/miniupnpd  

download https://github.com/jjm2473/luci  \
	applications/luci-app-upnp


echo -下载rtp2httpd
download https://github.com/stackia/rtp2httpd \
	openwrt-support/luci-app-rtp2httpd \
	openwrt-support/rtp2httpd
	
mv package/cus/luci-app-rtp2httpd/Makefile.versioned package/cus/luci-app-rtp2httpd/Makefile
mv package/cus/rtp2httpd/Makefile.versioned package/cus/rtp2httpd/Makefile




ln -sf ../feeds/luci/luci.mk package/luci.mk
ln -sf ../feeds/packages/lang package/lang



rm -rf tmp


